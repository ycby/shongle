import {describe, expect, test} from "vitest";
import {
    ShongleError,
    DuplicateFoundError,
    RecordNotFoundError,
    UnexpectedFileError,
    InvalidRequestError,
    RecordMissingDataError
} from "#root/src/errors/Errors.ts";

describe('Error HTTP status tests', () => {

    test('ShongleError defaults to 500', () => {
        expect(new ShongleError(-1, 'test').httpStatus).toBe(500);
    });

    test('InvalidRequestError maps to 400', () => {
        expect(new InvalidRequestError().httpStatus).toBe(400);
    });

    test('RecordNotFoundError maps to 404', () => {
        expect(new RecordNotFoundError('missing').httpStatus).toBe(404);
    });

    test('DuplicateFoundError maps to 409', () => {
        expect(new DuplicateFoundError('duplicate').httpStatus).toBe(409);
    });

    test('RecordMissingDataError maps to 422', () => {
        expect(new RecordMissingDataError().httpStatus).toBe(422);
    });

    test('UnexpectedFileError maps to 500', () => {
        expect(new UnexpectedFileError('file').httpStatus).toBe(500);
    });
});
