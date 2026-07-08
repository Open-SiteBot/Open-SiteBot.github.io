(() => {
  const toggle = document.querySelector('.menu-toggle');
  const menu = document.querySelector('.mobile-menu');
  if (toggle && menu) toggle.addEventListener('click', () => menu.classList.toggle('open'));

  document.querySelectorAll('[data-copy]').forEach(btn => {
    btn.addEventListener('click', async () => {
      const text = btn.getAttribute('data-copy');
      try { await navigator.clipboard.writeText(text); showToast('Komut kopyalandı'); }
      catch { showToast('Kopyalanamadı'); }
    });
  });

  const current = location.pathname.split('/').pop() || 'index.html';
  document.querySelectorAll('[data-nav]').forEach(a => {
    const href = a.getAttribute('href');
    if (href === current) a.classList.add('active');
  });

  document.querySelectorAll('[data-demo-auth]').forEach(form => {
    form.addEventListener('submit', (e) => {
      e.preventDefault();
      const email = form.querySelector('input[type="email"]')?.value || 'demo@sitebot.dev';
      localStorage.setItem('sitebot_demo_user', email);
      showToast('Demo hesap akışı tamamlandı');
      setTimeout(() => location.href = 'index.html', 700);
    });
  });

  function showToast(text){
    let toast = document.querySelector('.toast');
    if(!toast){ toast = document.createElement('div'); toast.className='toast'; document.body.appendChild(toast); }
    toast.textContent = text; toast.classList.add('show');
    clearTimeout(window.__sitebotToast);
    window.__sitebotToast = setTimeout(() => toast.classList.remove('show'), 2200);
  }
})();
