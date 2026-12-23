import {
    randomBytes,
    scrypt,
    timingSafeEqual,
    ScryptOptions
} from 'node:crypto';
import {
    promisify
} from 'node:util';

const scryptAsync = promisify(scrypt) as (
    password: string | Buffer,
    salt: string | Buffer,
    keylen: number,
    options: ScryptOptions,
) => Promise<Buffer>;

const cost = 16384;
const blockSize = 8;
const parallelization = 1;

const hashPassword = async (password: string): Promise<string> => {

    const options = {cost, blockSize, parallelization};

    const salt: Buffer = randomBytes(16);
    const derived = (await scryptAsync(password, salt, 64, options)) as Buffer;

    return `scrypt$${cost}$${blockSize}$${parallelization}$${salt.toString('base64url')}$${derived.toString('base64url')}`;
}

const verifyPassword = async (password: string, stored: string): Promise<boolean> => {

    const splitStored = stored.split('$');

    const derivedCost = Number(splitStored[1]);
    const derivedBlockSize = Number(splitStored[2]);
    const derivedParallelization = Number(splitStored[3]);

    if (splitStored.length !== 6) return false;
    if (splitStored[0] !== 'scrypt') return false;
    if (!Number.isInteger(derivedCost) || derivedCost <= 0) return false;
    if (!Number.isInteger(derivedBlockSize) || derivedBlockSize <= 0) return false;
    if (!Number.isInteger(derivedParallelization) || derivedParallelization <= 0) return false;
    if (!splitStored[4]) return false;
    if (!splitStored[5]) return false;

    const derivedOptions = {cost: derivedCost, blockSize: derivedBlockSize, parallelization: derivedParallelization};

    const hashedSalt = Buffer.from(splitStored[4], 'base64url');
    const hashedDerived = Buffer.from(splitStored[5], 'base64url');
    const hashedPassword = (await scryptAsync(password, hashedSalt, 64, derivedOptions)) as Buffer;

    if (hashedDerived.length !== hashedPassword.length) return false;
    return timingSafeEqual(hashedPassword, hashedDerived);
}

export {
    hashPassword,
    verifyPassword,
}