import express, {Request, Response, NextFunction} from 'express';

import {getStockRouter} from "#root/src/controllers/StockController.js";
import {getShortDataRouter} from "#root/src/controllers/ShortDataController.js";
import {getStockTransactionRouter} from "#root/src/controllers/StockTransactionController.js";
import {getDiaryEntryRouter} from "#root/src/controllers/DiaryEntryController.js";
import {getHealthRouter} from "#root/src/controllers/HealthController.js";
import {ShongleError} from "#root/src/errors/Errors.js";
import * as ResponseStandardiser from "#root/src/utilities/ResponseStandardiser.js";
import {APP_STATUS_CODES, HTTP_STATUS_CODES} from "#root/src/constants/constants.js";

const bigIntReplacer = (_key: string, value: unknown): unknown => {

    if (typeof value === 'bigint') return value.toString();
    return value;
}

const notFoundHandler = (_req: Request, res: Response) => {

    res.status(HTTP_STATUS_CODES.NOT_FOUND).json(
        ResponseStandardiser.generateErrorResponse(APP_STATUS_CODES.NO_RESULT, 'Route not found')
    );
}

const errorHandler = (err: Error, _req: Request, res: Response, _next: NextFunction) => {

    console.error(err.message);

    let response;
    let httpStatus = 500;

    if (err instanceof ShongleError) {

        response = ResponseStandardiser.generateErrorResponse(-100, err.message, err.supportingData);
        httpStatus = err.httpStatus;
    } else {

        response = ResponseStandardiser.generateErrorResponse(-1, "Unknown Error");
    }

    console.error(err.stack);
    res.status(httpStatus).json(response);
}

const createApp = () => {

    const app = express();

    app.use(express.json({limit: '500kb'}));

    app.set('json replacer', bigIntReplacer);

    app.use(getHealthRouter());
    app.use("/api/v1", [getStockRouter(), getShortDataRouter(), getStockTransactionRouter(), getDiaryEntryRouter()]);

    app.use(notFoundHandler);
    app.use(errorHandler);

    return app;
}

export {
    createApp
}
