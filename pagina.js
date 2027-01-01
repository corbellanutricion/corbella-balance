// Corbella Balance: menú, filtro de resultados, planes y mensaje de WhatsApp.
// Sin este archivo la página se lee completa y los botones siguen llevando a WhatsApp.
{
  const $ = s => document.querySelector(s), $$ = s => [...document.querySelectorAll(s)];
  const suave = matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth';

  // Menú en celular
  const barra = $('#barra'), abre = $('#abreMenu');
  const menu = si => { barra.classList.toggle('abierto', si); abre.setAttribute('aria-expanded', si); abre.setAttribute('aria-label', si ? 'Cerrar menú' : 'Abrir menú'); };
  abre.addEventListener('click', () => menu(!barra.classList.contains('abierto')));
  $$('#menu a').forEach(a => a.addEventListener('click', () => menu(false)));
  addEventListener('keydown', e => { if (e.key === 'Escape') menu(false); });

  // Resultados: filtro por objetivo y flechas
  const casos = $('#casos'), flechas = $('.flechas');
  const cabe = () => { flechas.hidden = casos.scrollWidth <= casos.clientWidth + 4; };
  $$('#filtros button').forEach(b => b.addEventListener('click', () => {
    $$('#filtros button').forEach(x => x.setAttribute('aria-pressed', x === b));
    $$('#casos article').forEach(a => { a.hidden = !!b.dataset.f && !a.dataset.o.split(' ').includes(b.dataset.f); });
    casos.scrollTo({ left: 0 });
    cabe();
  }));
  $$('.flechas button').forEach(b => b.addEventListener('click', () => {
    const paso = $('#casos article:not([hidden])').offsetWidth + 20;
    casos.scrollBy({ left: b.dataset.m * paso, behavior: suave });
  }));
  addEventListener('resize', cabe);
  cabe();

  // Pantallas de la app en grande
  const grande = $('#grande');
  $$('.telefonos .telefono').forEach(t => t.addEventListener('click', () => {
    const de = t.querySelector('img'), a = grande.querySelector('img');
    a.src = de.src; a.alt = de.alt;
    grande.showModal();
  }));
  grande.addEventListener('click', () => grande.close());

  // En celular la lista de cada plan empieza cerrada
  if (matchMedia('(max-width: 760px)').matches) $$('.otros details').forEach(d => { d.open = false; });

  // Planes: el tiempo elegido cambia el botón y el mensaje
  const PLAN = { completo: 'nutrición y entrenamiento (Programa Elite)', nutricion: 'solo nutrición (Plan Bronze)', entrenamiento: 'solo entrenamiento (Plan Silver)', base: 'plan sin seguimiento (Plan Base)' };
  const form = $('#preguntasRapidas'), meses = () => $('#tiempo input:checked').value;
  const valor = n => { const i = form.querySelector(`[name=${n}]:checked`); return i ? i.value : ''; };
  const armar = () => {
    const o = valor('objetivo'), p = valor('plan');
    const t = ['Hola Azael, quiero agendar mi evaluación inicial.'];
    if (o) t.push('Mi objetivo: ' + o + '.');
    if (PLAN[p]) t.push('Me interesa: ' + PLAN[p] + (p === 'completo' ? ', ' + meses() : '') + '.');
    if (p === 'orientame') t.push('Aún no sé qué plan elegir, ¿me orientas?');
    $('#mensaje').textContent = t.join('\n');
    $('#enviar').href = 'https://wa.me/524422037838?text=' + encodeURIComponent(t.join('\n'));
  };
  form.addEventListener('change', armar);
  form.addEventListener('submit', e => e.preventDefault());
  $$('#tiempo input').forEach(i => i.addEventListener('change', () => { $('#botonCompleto').textContent = 'Empezar con ' + meses(); armar(); }));
  $$('[data-plan]').forEach(a => a.addEventListener('click', () => { form.querySelector(`[name=plan][value=${a.dataset.plan}]`).checked = true; armar(); }));
  armar(); // el navegador puede recordar respuestas al regresar
}
