#!/usr/bin/env node
// @0xjitsu/skills — CLI for managing Jitsu Skills ecosystem
// Usage: npx @0xjitsu/skills [command]

const { execSync } = require('child_process');
const path = require('path');
const fs = require('fs');

const SKILLS_DIR = path.join(__dirname, '..', 'skills');
const CLAUDE_SKILLS_DIR = path.join(process.env.HOME, '.claude', 'skills');
const SKILL_DATA = path.join(SKILLS_DIR, 'skill-data.json');

const PERSONAS = {
  'campaign-ops': { icon: '📤', color: '\x1b[34m' },
  'ship-captain': { icon: '🚀', color: '\x1b[35m' },
  'guardian':     { icon: '🛡️',  color: '\x1b[31m' },
  'machinist':    { icon: '⚙️',  color: '\x1b[33m' },
  'architect':    { icon: '🏗️',  color: '\x1b[32m' },
  'researcher':   { icon: '🔬', color: '\x1b[36m' },
  'coordinator':  { icon: '🤝', color: '\x1b[35m' },
};
const RESET = '\x1b[0m';
const BOLD = '\x1b[1m';
const DIM = '\x1b[2m';

function getSkills() {
  const dirs = fs.readdirSync(SKILLS_DIR).filter(d => {
    const p = path.join(SKILLS_DIR, d);
    return fs.statSync(p).isDirectory() && fs.existsSync(path.join(p, 'SKILL.md'));
  });
  return dirs.map(name => {
    const md = fs.readFileSync(path.join(SKILLS_DIR, name, 'SKILL.md'), 'utf8');
    const personaMatch = md.match(/persona:\s*(\S+)/);
    const persona = personaMatch ? personaMatch[1] : 'unknown';
    const installed = fs.existsSync(path.join(CLAUDE_SKILLS_DIR, name));
    return { name, persona, installed };
  });
}

function list() {
  const skills = getSkills();
  console.log(`\n${BOLD}╔══════════════════════════════════════════════╗${RESET}`);
  console.log(`${BOLD}║  @0xjitsu/skills — Skill Inventory            ║${RESET}`);
  console.log(`${BOLD}╚══════════════════════════════════════════════╝${RESET}\n`);

  const grouped = {};
  skills.forEach(s => {
    if (!grouped[s.persona]) grouped[s.persona] = [];
    grouped[s.persona].push(s);
  });

  let installed = 0, total = 0;
  for (const [persona, items] of Object.entries(grouped)) {
    const p = PERSONAS[persona] || { icon: '?', color: '' };
    console.log(`  ${p.color}${p.icon} ${persona.toUpperCase()}${RESET}`);
    items.forEach(s => {
      const status = s.installed ? '\x1b[32m✓\x1b[0m' : '\x1b[2m○\x1b[0m';
      console.log(`    ${status} ${s.name}`);
      if (s.installed) installed++;
      total++;
    });
    console.log('');
  }
  console.log(`  ${DIM}${installed}/${total} skills installed${RESET}\n`);
}

function install() {
  const skills = getSkills();
  let count = 0;
  skills.forEach(s => {
    const target = path.join(CLAUDE_SKILLS_DIR, s.name);
    const source = path.join(SKILLS_DIR, s.name);
    if (!fs.existsSync(target)) {
      fs.symlinkSync(source, target);
      console.log(`  ✓ Installed ${s.name}`);
      count++;
    }
  });
  if (count === 0) {
    console.log('  All skills already installed.');
  } else {
    console.log(`\n  ${count} skills installed. Restart Claude Code to activate.`);
  }
}

function uninstall() {
  const skills = getSkills();
  let count = 0;
  skills.forEach(s => {
    const target = path.join(CLAUDE_SKILLS_DIR, s.name);
    if (fs.existsSync(target) && fs.lstatSync(target).isSymbolicLink()) {
      const linkTarget = fs.readlinkSync(target);
      if (linkTarget.includes('jitsu-skills')) {
        fs.unlinkSync(target);
        console.log(`  ✗ Removed ${s.name}`);
        count++;
      }
    }
  });
  console.log(`\n  ${count} skills removed.`);
}

function tree() {
  if (!fs.existsSync(SKILL_DATA)) {
    console.log('skill-data.json not found.');
    return;
  }
  const data = JSON.parse(fs.readFileSync(SKILL_DATA, 'utf8'));
  console.log(`\n${BOLD}  Skill Tree${RESET}\n`);

  const byTier = {};
  data.nodes.forEach(n => {
    if (!byTier[n.tier]) byTier[n.tier] = [];
    byTier[n.tier].push(n);
  });

  for (const tier of Object.keys(byTier).sort()) {
    const label = tier === '0' ? 'Core' : `Tier ${tier}`;
    console.log(`  ${DIM}── ${label} ──${RESET}`);
    byTier[tier].forEach(n => {
      const persona = data.personas.find(p => p.id === n.persona);
      const icon = persona ? persona.icon : '●';
      const status = n.status === 'mastered' ? '★' : n.status === 'locked' ? '🔒' : '◉';
      const prereqs = n.prerequisites.length ? ` ${DIM}← ${n.prerequisites.join(', ')}${RESET}` : '';
      console.log(`    ${status} ${icon} ${n.label}${prereqs}`);
    });
    console.log('');
  }
}

// Main
const cmd = process.argv[2] || 'help';
switch (cmd) {
  case 'list': list(); break;
  case 'install': install(); break;
  case 'uninstall': uninstall(); break;
  case 'tree': tree(); break;
  case 'help':
  default:
    console.log(`
  ${BOLD}@0xjitsu/skills${RESET} — Persona-based AI skill ecosystem

  ${BOLD}Usage:${RESET}
    npx @0xjitsu/skills <command>

  ${BOLD}Commands:${RESET}
    list        Show all available skills and installation status
    install     Symlink all skills into ~/.claude/skills/
    uninstall   Remove symlinked skills
    tree        Display ASCII skill tree with prerequisites
    help        Show this help message

  ${BOLD}Examples:${RESET}
    npx @0xjitsu/skills list
    npx @0xjitsu/skills install
    npx @0xjitsu/skills tree
`);
}
