import {executeQuery} from "#root/src/db/db.js";

const checkDatabase = async (): Promise<void> => {

    await executeQuery({
        sql: 'SELECT 1'
    });
}

export {
    checkDatabase
}
