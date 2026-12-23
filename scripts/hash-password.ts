import { hashPassword } from "#root/src/utilities/PasswordHelper.js";
import { createInterface } from "node:readline/promises";
import { stdin as input, stderr as output } from "node:process";

const rl = createInterface({input, output});
const password = await rl.question("Password: ");
rl.close();

if (!password) {
    console.error("Password cannot be empty");
    process.exit(1);
}

console.log(await hashPassword(password));