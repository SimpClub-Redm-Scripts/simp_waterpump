const bar = document.getElementById('bar');
const fill = document.getElementById('fill');
const label = document.getElementById('label');

window.addEventListener('message', (event) => {
  const data = event.data || {};
  if (data.action === 'progress') {
    bar.classList.remove('hidden');
    if (data.label) label.textContent = data.label;
    fill.style.transition = 'none';
    fill.style.width = Math.max(0, Math.min(100, data.pct || 0)) + '%';
  }
  if (data.action === 'stop') {
    bar.classList.add('hidden');
    fill.style.width = '0%';
  }
});
