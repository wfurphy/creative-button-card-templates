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
 * @param {object} options Test options
 * @param {Map} options.storage LocalStorage contents carried between runs
 * @param {string} options.haVersion Home Assistant version
 * @param {object} options.settings `check_version` settings
 * @returns {Promise<{toast: object|undefined, consoleArgs: any[]}>} The notification and console output
 */
const check = async (data, { storage = new Map(), haVersion = '2026.12.0', settings = {} } = {}) => {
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
    { __cbc_version: 'v0.3.3', __cbc_settings: { check_version: { auto: true, notify: true, ...settings } } },
    { toast: (options) => { toast = options; } },
  );
  const cbcjs = new CreativeButtonCardsJS({ panelUrl: 'lovelace', panels: {}, config: { version: haVersion } });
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
  const title = 'Creative Button-Card Update Available';
  const message = 'Requires Button-Card 7.1, 100% worth it %c';

  // HA 2026.12+ shows the message on its own line via supportingText.
  const withMessage = await check({ version: 'v0.4.0', message: `  ${message}  ` });
  assert(withMessage.toast?.message === title, `Unexpected toast title: ${withMessage.toast?.message}`);
  assert(withMessage.toast?.supportingText === message, `Toast missing message line: ${withMessage.toast?.supportingText}`);
  assert(withMessage.consoleArgs[0].includes(message.replaceAll('%', '%%')), 'Console output missing the escaped message');
  assert(placeholders(withMessage.consoleArgs[0]) === withMessage.consoleArgs.length - 1, 'Console styles do not match placeholders');

  // Older HA can't show supportingText, so the message is appended to the title.
  for (const haVersion of ['2026.11.3', 'unknown']) {
    const older = await check({ version: 'v0.4.0', message }, { haVersion });
    assert(older.toast?.message === `${title}: ${message}`, `Message not appended on HA ${haVersion}: ${older.toast?.message}`);
    assert(older.toast?.supportingText === undefined, `supportingText sent to HA ${haVersion}`);
  }

  for (const data of [{ version: 'v0.4.0' }, { version: 'v0.4.0', message: 42 }, { version: 'v0.4.0', message: '   ' }]) {
    const result = await check(data);
    assert(result.toast?.message === title && result.toast?.supportingText === undefined, `Unexpected toast for ${JSON.stringify(data)}`);
    assert(placeholders(result.consoleArgs[0]) === result.consoleArgs.length - 1, 'Console styles do not match placeholders');
    assert(placeholders(result.consoleArgs[0]) === 5, `Unexpected console lines for ${JSON.stringify(data)}`);
  }

  const storage = new Map();
  await check({ version: 'v0.4.0', message }, { storage });
  const cleared = await check({ version: 'v0.4.0' }, { storage });
  assert(cleared.toast?.supportingText === undefined, 'Stored message was not cleared when the API stopped sending one');

  const disabled = await check({ version: 'v0.4.0', message }, { settings: { notify: false, notify_message: true } });
  assert(disabled.toast === undefined, 'Update notification shown with notify disabled');

  // No update: the message only notifies when notify_message is enabled (default false).
  const current = await check({ version: 'v0.3.3', message: 'Thanks for updating' });
  assert(current.toast === undefined, 'Message notification shown by default without an update');
  assert(current.consoleArgs[0].includes('Thanks for updating'), 'Console output missing message when up to date');

  const optedIn = await check({ version: 'v0.3.3', message: 'Thanks for updating' }, { settings: { notify_message: true } });
  assert(optedIn.toast?.message === 'Creative Button-Card Templates', `Unexpected message toast title: ${optedIn.toast?.message}`);
  assert(optedIn.toast?.supportingText === 'Thanks for updating', 'Message toast missing the message');
  assert(optedIn.toast?.action === undefined, 'Message toast without an update offered an update action');

  const optedInNoMessage = await check({ version: 'v0.3.3' }, { settings: { notify_message: true } });
  assert(optedInNoMessage.toast === undefined, 'Notification shown without an update or message');

  assert(problems.length === 0, `Unexpected console errors or warnings: ${JSON.stringify(problems)}`);
  console.log('Update message tests passed.');
})().catch((error) => {
  process.stderr.write(`${error.stack}\n`);
  process.exit(1);
});
EOF
