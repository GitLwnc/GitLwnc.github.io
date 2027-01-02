(() => {
  'use strict';

  const root = document.documentElement;
  const theme = document.querySelector('.theme');
  let preference = root.dataset.theme;
  function renderTheme() {
    const mode = preference === 'light' ? 'light' : 'dark';
    root.dataset.theme = mode;
    theme.setAttribute('aria-label', mode === 'dark' ? 'Switch to light theme' : 'Switch to dark theme');
  }
  renderTheme();
  theme.hidden = false;
  theme.addEventListener('click', () => {
    preference = root.dataset.theme === 'dark' ? 'light' : 'dark';
    renderTheme();
    try { localStorage.setItem('yy-appearance', preference); } catch (error) { /* private browsing */ }
  });
  window.addEventListener('pageshow', () => {
    try { preference = localStorage.getItem('yy-appearance'); } catch (error) { /* use this tab's setting */ }
    renderTheme();
  });

  const print = document.querySelector('.print');
  if (print) {
    print.hidden = false;
    print.addEventListener('click', () => window.print());
  }

  // A direct link remains usable if the browser has no native dialog support.
  const viewer = document.querySelector('.viewer');
  if (viewer?.showModal) {
    const body = viewer.querySelector('.viewer-body');
    const original = viewer.querySelector('.original');
    const close = viewer.querySelector('button');
    close.addEventListener('click', () => viewer.close());
    viewer.addEventListener('click', event => {
      if (event.target === viewer) viewer.close();
    });
    viewer.addEventListener('close', () => {
      const video = body.querySelector('video');
      if (video) {
        video.pause();
        video.removeAttribute('src');
        video.load();
      }
      body.replaceChildren();
    });
    document.querySelectorAll('[data-view]').forEach(link => {
      link.addEventListener('click', event => {
        if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || event.button !== 0) return;
        event.preventDefault();
        const isVideo = link.dataset.view === 'video';
        const panels = link.querySelector('.fractal-panels, .volume-panels');
        const media = panels ? panels.cloneNode(true) : document.createElement(isVideo ? 'video' : 'img');
        const caption = link.dataset.caption;
        if (isVideo) {
          media.controls = true;
          media.playsInline = true;
          media.muted = true;
          media.setAttribute('aria-label', caption);
          if (link.dataset.format) media.dataset.format = link.dataset.format;
          if (link.dataset.poster) media.poster = link.dataset.poster;
        } else if (panels) {
          // Each panel crops a different part of the same full-resolution figure.
          media.querySelectorAll('img').forEach(image => {
            image.loading = 'eager';
            image.src = link.href;
          });
        } else {
          media.alt = link.dataset.alt || link.querySelector('img')?.alt || caption;
          if (link.classList.contains('figure-square')) media.classList.add('figure-square');
        }
        viewer.querySelector('h2').textContent = caption;
        original.href = link.href;
        if (!panels) media.src = link.href;
        original.textContent = isVideo ? 'Open original video ↗' : 'Open full-size image ↗';
        body.replaceChildren(media);
        if (link.dataset.note) {
          const note = document.createElement('p');
          note.className = 'figure-note';
          note.textContent = link.dataset.note;
          body.append(note);
        }
        viewer.showModal();
        viewer.scrollTop = 0;
        if (isVideo) media.play().catch(() => { /* native controls allow manual playback */ });
      });
    });
  }

  document.querySelectorAll('[data-copy]').forEach(button => {
    const normal = button.textContent;
    let feedback;
    button.hidden = false;
    button.setAttribute('aria-live', 'polite');
    button.addEventListener('click', async () => {
      const citation = button.dataset.copy;
      try {
        await navigator.clipboard.writeText(citation);
        button.textContent = 'Copied ✓';
        clearTimeout(feedback);
        feedback = setTimeout(() => { button.textContent = normal; }, 1800);
      } catch (error) {
        // On insecure origins or when clipboard access is denied, offer a selectable citation.
        const row = button.parentElement;
        if (!row.nextElementSibling?.matches('.manual-copy')) {
          const field = document.createElement('textarea');
          field.className = 'manual-copy';
          field.readOnly = true;
          field.setAttribute('aria-label', 'Select and copy this citation');
          field.value = citation;
          row.after(field);
          field.addEventListener('keydown', e => {
            if (e.key === 'Escape') { field.remove(); button.focus(); }
          });
        }
        row.nextElementSibling.focus();
        row.nextElementSibling.select();
      }
    });
  });

  const tools = document.querySelector('.tools');
  if (!tools) return;
  const search = tools.querySelector('input');
  const searchButton = tools.querySelector('.search-toggle');
  const filters = [...tools.querySelectorAll('[data-filter]')];
  const groups = [...document.querySelectorAll('[data-group]')];
  const noResults = document.querySelector('.no-results');
  const count = document.querySelector('.legend output');
  const normalize = value => value.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
  const records = [...document.querySelectorAll('[data-record]')].map(el => {
    const fields = [...el.querySelectorAll('h3, .authors, .venue, time, .status')].map(e => e.textContent);
    const names = [...el.querySelectorAll('.publication-author[title]')].map(e => e.title);
    return {
      el, group: el.closest('[data-group]').dataset.group,
      text: normalize([...fields, ...names, el.dataset.doi].join(' '))
    };
  });
  let type = 'all';
  function applyFilter() {
    const words = normalize(search.value.trim()).split(/\s+/);
    let matches = 0;
    for (const row of records) {
      row.el.hidden = (type !== 'all' && row.group !== type) || !words.every(word => row.text.includes(word));
      if (!row.el.hidden) matches++;
    }
    groups.forEach(el => { el.hidden = !el.querySelector('[data-record]:not([hidden])'); });
    filters.forEach(button => button.setAttribute('aria-pressed', String(button.dataset.filter === type)));
    count.textContent = matches + ' / ' + records.length + ' records';
    noResults.hidden = matches > 0;
  }
  function toggleSearch() {
    const field = search.parentElement;
    field.hidden = !field.hidden;
    searchButton.setAttribute('aria-expanded', String(!field.hidden));
    if (field.hidden) {
      search.value = '';
      applyFilter();
      searchButton.focus();
    } else search.focus();
  }
  filters.forEach(button => button.addEventListener('click', () => { type = button.dataset.filter; applyFilter(); }));
  searchButton.addEventListener('click', toggleSearch);
  search.addEventListener('input', applyFilter);
  search.addEventListener('keydown', event => {
    if (event.key === 'Escape') { event.preventDefault(); toggleSearch(); }
  });
  noResults.querySelector('button').addEventListener('click', () => {
    type = 'all';
    search.value = '';
    applyFilter();
    if (search.parentElement.hidden) filters[0].focus();
    else search.focus();
  });
  tools.hidden = false;
  applyFilter();
})();
