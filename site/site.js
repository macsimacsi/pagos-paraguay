{
  const $ = (s, root = document) => root.querySelector(s), $$ = (s, root = document) => [...root.querySelectorAll(s)]

  // Catálogo: filtra por empresa y lenguaje. Las de "Varios" aparecen solo sin filtro de lenguaje.
  const filtrar = () => {
    const e = $("[name=e]:checked").value, l = $("[name=l]:checked").value
    let n = 0
    for (const li of $$("#lista li")) {
      li.hidden = Boolean((e && li.dataset.e !== e) || (l && li.dataset.l !== l))
      if (!li.hidden) n++
    }
    $("#cuenta").textContent = n === 1 ? "1 resultado" : `${n} resultados`
    $("#hueco").hidden = n > 0
    if (!n) $("#hueco").textContent = `No encontramos ninguna de ${e} para ${l}. Si estás por hacerla, los tips y las pruebas de abajo te sirven igual.`
  }
  $("#filtros").addEventListener("change", filtrar)
  filtrar()

  // Pruebas: el avance se guarda por empresa en este navegador.
  const KEY = "pagos-paraguay:pruebas"
  let hechas = {}
  try { hechas = JSON.parse(localStorage.getItem(KEY)) || {} } catch {}
  const cajas = $$("#casos input")
  const empresa = () => $("[name=pe]:checked")
  const pintar = () => {
    const k = empresa().value, lista = hechas[k] || []
    for (const p of $$("#casos [data-p]")) p.hidden = p.dataset.p !== k
    for (const c of cajas) c.checked = lista.includes(c.dataset.id)
    $("#avance").textContent = `${lista.length} de ${cajas.length} probados`
    $("#barra").style.width = `${lista.length / cajas.length * 100}%`
  }
  for (const r of $$("[name=pe]")) r.addEventListener("change", pintar)
  $("#casos").addEventListener("change", () => {
    hechas[empresa().value] = cajas.filter(c => c.checked).map(c => c.dataset.id)
    try { localStorage.setItem(KEY, JSON.stringify(hechas)) } catch {}
    pintar()
  })
  $("#copiar").addEventListener("click", async ({ currentTarget: b }) => {
    const texto = $$("#casos li").map(li => {
      const c = $("input", li)
      return `- [${c.checked ? "x" : " "}] **${$("label span", li).textContent}.** ${$("[data-p]:not([hidden])", li).textContent} Resultado correcto: ${$("div:last-child p", li).textContent}`
    }).join("\n")
    const antes = "Copiar la lista en Markdown"
    try { await navigator.clipboard.writeText(`## Pruebas de ${empresa().nextElementSibling.textContent}\n\n${texto}\n`); b.textContent = "Copiada" } catch { b.textContent = "No se pudo copiar" }
    setTimeout(() => { b.textContent = antes }, 1600)
  })
  pintar()
}
