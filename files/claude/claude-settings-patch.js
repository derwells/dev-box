const fs = require('fs');
const settingsPath = process.env.HOME + '/.claude/settings.json';
let settings = {};
try { settings = JSON.parse(fs.readFileSync(settingsPath, 'utf8')); } catch {}
Object.assign(settings, {
  effortLevel: "medium",
  promptSuggestionEnabled: false,
  tui: "fullscreen",
  autoMemoryEnabled: false,
  skipDangerousModePermissionPrompt: true,
  theme: "light",
  statusLine: {
    type: "command",
    command: "bash " + process.env.HOME + "/.claude/statusline-command.sh"
  }
});
// The attention panel is retired: remove its hooks and our old @ci hooks, and
// keep unrelated Notification/Stop hooks.
settings.hooks = settings.hooks || {};
for (const event of ['Notification', 'Stop']) {
  const groups = (settings.hooks[event] || []).map(group => ({
    ...group,
    hooks: (group.hooks || []).filter(hook =>
      !/tmux-attention\.sh|tmux set.*@ci/.test(hook.command || ''))
  })).filter(group => group.hooks.length);
  if (groups.length) settings.hooks[event] = groups;
  else delete settings.hooks[event];
}
fs.writeFileSync(settingsPath, JSON.stringify(settings, null, 2));
