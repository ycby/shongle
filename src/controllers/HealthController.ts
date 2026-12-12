import express, {Request, Response} from 'express';
import * as HealthService from '#root/src/services/HealthService.js';
import * as ResponseStandardiser from "#root/src/utilities/ResponseStandardiser.js";
import {APP_STATUS_CODES, HTTP_STATUS_CODES} from "#root/src/constants/constants.js";

const getHealthRouter = () => {

    const basePath = "/health";
    let router = express.Router();

    router.get(basePath, getHealth);

    return router;
}

const getHealth = async (_req: Request, res: Response) => {

    try {
        await HealthService.checkDatabase();

        return res.status(HTTP_STATUS_CODES.SUCCESS).json(
            ResponseStandardiser.generateStandardResponse(
                APP_STATUS_CODES.SUCCESS,
                'ok',
                {db: 'up'}
            )
        );
    } catch (err) {

        console.error('Health check failed', err);

        //Like this to avoid the catch all using next
        //To refactor once revamp the error handling
        return res.status(HTTP_STATUS_CODES.SERVICE_UNAVAILABLE).json(
            ResponseStandardiser.generateErrorResponse(
                APP_STATUS_CODES.NO_RESULT,
                'Service unavailable'
            )
        );
    }
}

export {
    getHealthRouter
}
