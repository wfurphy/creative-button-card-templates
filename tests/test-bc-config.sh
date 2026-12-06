#!/usr/bin/env bash

# Verify the bc_config `__config` template returns the resolved card config for the
# reactive property layouts used by Button-Card 7.0 and 7.1+ (issue #23).
set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v node > /dev/null; then
  echo 'node is required to evaluate the bc_config JS template.' >&2
  exit 1
fi

node - "$repository_root/addons/bc_config.yaml" <<'EOF'
const { readFileSync } = require('node:fs');

const source = readFileSync(process.argv[2], 'utf8');
const template = source.match(/__config:[\s\S]*?\[\[\[([\s\S]*?)\]\]\]/)?.[1];
if (!template) throw new Error('Could not find the __config JS template in bc_config.yaml');

/**
 * Build a card element that stores reactive properties the way Lit 3 does: a prototype
 * accessor per property backed by a Symbol keyed own property, created on first assignment.
 * @param {string[]} properties reactive property names declared on the card
 * @returns {object} an element instance
 */
const createCard = (properties) => {
  class Card {}
  for (const name of properties) {
    const key = Symbol();
    Object.defineProperty(Card.prototype, name, {
      get() { return this[key]; },
      set(value) { this[key] = value; },
    });
  }
  return new Card();
};

/**
 * Evaluate a JS template the same way Button-Card does, with the card bound to `this`.
 * @param {object} card element the template runs against
 * @returns {*} the template result
 */
const evaluate = (card) => new Function(
  'states', 'entity', 'user', 'hass', 'variables', 'html', 'helpers', `'use strict'; ${template}`,
).call(card, {}, undefined, {}, {}, {}, undefined, {});

const config = { type: 'custom:button-card', name: 'Kitchen', template: ['bc_config'] };

// Button-Card 7.0: `_config` is the first reactive property assigned.
const card70 = createCard(['_hass', '_config', 'preview']);
card70.preview = false;
card70._config = config;

// Button-Card 7.1+: setConfig assigns `_configError = undefined` before `_config`.
const card71 = createCard(['_hass', '_config', 'preview', '_configError']);
card71.preview = false;
card71._configError = undefined;
card71._config = config;

for (const [label, card] of [['7.0', card70], ['7.1', card71]]) {
  const result = evaluate(card);
  if (result !== config) {
    throw new Error(`bc_config returned ${JSON.stringify(result)} for the Button-Card ${label} layout`);
  }
}

console.log('bc_config tests passed.');
EOF
