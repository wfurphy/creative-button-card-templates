#!/usr/bin/env bash

# Verify cbcJS shows the optional update API message in the console and update notification,
# and ignores a missing or invalid message without errors.
set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v node > /dev/null; then
  echo 'node is required to evaluate the cbcjs JS templates.' >&2
  exit 1
fi

node - "$repository_root/addons/cbcjs.yaml" <<'EOF'
const { readFileSync } = require('node:fs');

const source = readFileSync(process.argv[2], 'utf8');

/**
 * Extract a variable's JS template body from cbcjs.yaml.
 * @param {string} name Variable name
 * @returns {string} The JS inside `[[[ ... ]]]`
 */
const templateFor = (name) => {
  const body = source.match(new RegExp(`\\n    ${name}: >\\n\\s*\\[\\[\\[([\\s\\S]*?)\\n\\s*\\]\\]\\]`))?.[1];
  if (!body) throw new Error(`Could not find the ${name} JS template in cbcjs.yaml`);
  return body;
};

/**
 * Evaluate a JS template the same way Button-Card does.
 * @param {string} name Variable name
 * @param {object} variables Template variables
 * @param {object} helpers Template helpers
 * @returns {*} The template result
 */
const evaluate = (name, variables, helpers) => new Function(
  'states', 'entity', 'user', 'hass', 'variables', 'html', 'helpers', `'use strict'; ${templateFor(name)}`,
)({}, undefined, {}, {}, variables, undefined, helpers);

globalThis.window = { location: { pathname: '/lovelace/0' }, open() {} };
globalThis.CBCError = evaluate('__cbc_error', {}, {});
globalThis.CBCWarn = evaluate('__cbc_warn', {}, {});

const problems = [];
console.error = (...args) => problems.push(['error', ...args]);
console.warn = (...args) => problems.push(['warn', ...args]);
console.debug = () => {};

/**
 * Run a version check against a mocked update API and capture what the user sees.
 * @param {object} data `data` returned by the update API
 * @param {Map} storage LocalStorage contents carried between runs
 * @returns {Promise<{toast: object|undefined, consoleArgs: any[]}>} The notification and console output
 */
const check = async (data, storage = new Map()) => {
  globalThis.localStorage = {
    getItem: (key) => (storage.has(key) ? storage.get(key) : null),
    setItem: (key, value) => storage.set(key, String(value)),
    removeItem: (key) => storage.delete(key),
  };
  globalThis.fetch = async () => ({ ok: true, json: async () => ({ data }) });

  let toast;
  let consoleArgs = [];
  console.info = (...args) => { consoleArgs = args; };

  const CreativeButtonCardsJS = evaluate(
    '__cbc_js_class',
    { __cbc_version: 'v0.3.3', __cbc_settings: { check_version: { auto: true, notify: true } } },
    { toast: (options) => { toast = options; } },
  );
  const cbcjs = new CreativeButtonCardsJS({ panelUrl: 'lovelace', panels: {} });
  await cbcjs.init(true);
  cbcjs.__renderConsole();
  return { toast, consoleArgs };
};

/**
 * Fail the test with a message.
 * @param {boolean} condition Condition that must be true
 * @param {string} message Failure message
 */
const assert = (condition, message) => {
  if (!condition) throw new Error(message);
};

/**
 * Number of `%c` style placeholders in a console format string, ignoring escaped `%%`.
 * @param {string} format Console format string
 * @returns {number} Placeholder count
 */
const placeholders = (format) => format.replaceAll('%%', '').split('%c').length - 1;

(async () => {
  const message = 'Requires Button-Card 7.1, 100% worth it %c';
  const withMessage = await check({ version: 'v0.4.0', message: `  ${message}  ` });
  assert(withMessage.toast?.message === `Creative Button-Card Update Available: ${message}`, `Toast missing message: ${withMessage.toast?.message}`);
  assert(withMessage.consoleArgs[0].includes(message.replaceAll('%', '%%')), 'Console output missing the escaped message');
  assert(placeholders(withMessage.consoleArgs[0]) === withMessage.consoleArgs.length - 1, 'Console styles do not match placeholders');

  for (const data of [{ version: 'v0.4.0' }, { version: 'v0.4.0', message: 42 }, { version: 'v0.4.0', message: '   ' }]) {
    const result = await check(data);
    assert(result.toast?.message === 'Creative Button-Card Update Available', `Unexpected toast for ${JSON.stringify(data)}`);
    assert(placeholders(result.consoleArgs[0]) === result.consoleArgs.length - 1, 'Console styles do not match placeholders');
    assert(placeholders(result.consoleArgs[0]) === 5, `Unexpected console lines for ${JSON.stringify(data)}`);
  }

  const storage = new Map();
  await check({ version: 'v0.4.0', message }, storage);
  const cleared = await check({ version: 'v0.4.0' }, storage);
  assert(cleared.toast?.message === 'Creative Button-Card Update Available', 'Stored message was not cleared when the API stopped sending one');

  const current = await check({ version: 'v0.3.3', message: 'Thanks for updating' });
  assert(current.toast === undefined, 'Notification shown without an update');
  assert(current.consoleArgs[0].includes('Thanks for updating'), 'Console output missing message when up to date');

  assert(problems.length === 0, `Unexpected console errors or warnings: ${JSON.stringify(problems)}`);
  console.log('Update message tests passed.');
})().catch((error) => {
  process.stderr.write(`${error.stack}\n`);
  process.exit(1);
});
EOF
