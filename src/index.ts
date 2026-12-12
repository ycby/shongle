import https from 'https';
import fs from 'fs';

import {CurrencyCache} from "#root/src/utilities/DataCache.js";
import {executeQuery, closePool} from "#root/src/db/db.js";
import {Currency} from "#root/src/types.js";
import {createApp} from "#root/src/app.js";

const SHUTDOWN_TIMEOUT_MS = 10_000;

const validateEnv = () => {

	if (!process.env.SERVER_PORT) {

		console.error('Missing port');
		process.exit(1);
	}
}

const readCerts = () => {

	const privateKeyPath = process.env.PRIVATE_KEY;
	const certificatePath = process.env.CERTIFICATE;

	if (!privateKeyPath || !certificatePath) {

		console.error('Missing filepath for credentials');
		process.exit(1);
	}

	const privateKey = fs.readFileSync(privateKeyPath);
	const certificate = fs.readFileSync(certificatePath);

	return {
		key: privateKey,
		cert: certificate,
	}
}

const installShutdownHandlers = (server: https.Server) => {

	let shuttingDown = false;

	const shutdown = async (signal: NodeJS.Signals) => {

		if (shuttingDown) return;
		shuttingDown = true;

		console.log(`Received ${signal}, shutting down...`);

		const forceExit = setTimeout(() => {

			console.error('Shutdown timed out, forcing exit');
			process.exit(1);
		}, SHUTDOWN_TIMEOUT_MS);
		forceExit.unref();

		server.close(async (err) => {

			try {
				if (err) throw err;

				await closePool();
				console.log('Shutdown complete');
				process.exit(0);
			} catch (e) {

				console.error('Error during shutdown', e);
				process.exit(1);
			}
		});

		//don't let idle keep-alive sockets hold the server open
		server.closeIdleConnections();
	}

	process.on('SIGTERM', () => void shutdown('SIGTERM'));
	process.on('SIGINT', () => void shutdown('SIGINT'));
}

validateEnv();

const credentials = readCerts();
const app = createApp();
const server = https.createServer(credentials, app);

const port = process.env.SERVER_PORT

//init static caches
await CurrencyCache.init(async () => {

	return await executeQuery<Currency>({
		sql: `SELECT ISO_code, decimal_places FROM Currencies`
	});
}, (element) => element.ISO_code);

server.listen(port, () => {
	console.log(`HTTPS Listening on PORT ${port}`)
});

installShutdownHandlers(server);
