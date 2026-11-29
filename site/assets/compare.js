(() => {
  const bar = document.querySelector(".cmp-bar");
  if (!bar) return;

  const shelf = document.querySelector("#cmp-shelf");
  const triggers = {
    a: document.querySelector("#cmp-trigger-a"),
    b: document.querySelector("#cmp-trigger-b"),
  };
  const cards = [...document.querySelectorAll(".cmp-card")];
  const byName = new Map(cards.map((card) => [card.dataset.name, card.dataset]));
  const layerA = document.querySelector("#cmp-layer-a");
  const layerB = document.querySelector("#cmp-layer-b");
  const legendA = document.querySelector("#cmp-legend-a");
  const legendB = document.querySelector("#cmp-legend-b");
  const frame = document.querySelector("#cmp-frame");
  const range = document.querySelector("#cmp-range");
  const rangeOut = document.querySelector("#cmp-range-out");
  const scrollButtons = [...document.querySelectorAll(".cmp-segmented [data-scroll]")];
  const chip = document.querySelector("#cmp-chip");
  const targetName = document.querySelector("#cmp-target-name");
  const closeButton = document.querySelector("#cmp-close");
  const swap = document.querySelector("#cmp-swap");

  const query = new URLSearchParams(location.search);
  const known = (name) => byName.has(name);
  const defaults = { a: triggers.a.dataset.name, b: triggers.b.dataset.name };
  const state = {
    a: known(query.get("a")) ? query.get("a") : defaults.a,
    b: known(query.get("b")) ? query.get("b") : defaults.b,
    scroll: query.get("s") === "scrolled" ? "scrolled" : "top",
    wipe: 50,
  };

  const thumb = (name, width) => byName.get(name).top.replace("w_1600", `w_${width}`);

  const grid = document.querySelector(".cmp-grid");
  const more = document.querySelector("#cmp-more");
  const updateMore = () => {
    const overflow = grid.scrollHeight > grid.clientHeight + 1;
    const atEnd = grid.scrollTop + grid.clientHeight >= grid.scrollHeight - 2;
    more.hidden = !overflow || atEnd;
    shelf.toggleAttribute("data-overflow", overflow && !atEnd);
  };
  grid.addEventListener("scroll", updateMore);

  function applyState({ url = false } = {}) {
    const a = byName.get(state.a);
    const b = byName.get(state.b);

    layerA.src = a[state.scroll];
    layerA.alt = `${a.name}, A`;
    layerB.src = b[state.scroll];
    layerB.alt = `${b.name}, B`;
    legendA.textContent = a.name;
    legendB.textContent = b.name;

    for (const slot of ["a", "b"]) {
      const trigger = triggers[slot];
      trigger.querySelector(".cmp-name").textContent = state[slot];
      trigger.querySelector(".cmp-thumb").src = thumb(state[slot], 300);
      trigger.setAttribute("aria-label", `${slot.toUpperCase()}: ${state[slot]}`);
      trigger.dataset.name = state[slot];
    }

    for (const button of scrollButtons) {
      const active = button.dataset.scroll === state.scroll;
      button.toggleAttribute("data-active", active);
      button.setAttribute("aria-pressed", String(active));
    }

    if (url) {
      const next = new URL(location);
      next.searchParams.set("a", state.a);
      next.searchParams.set("b", state.b);
      next.searchParams.set("s", state.scroll);
      history.replaceState(null, "", next);
    }
  }

  let dragging = false;
  let frameRect = null;

  const setWipe = (value) => {
    const clamped = Math.max(0, Math.min(100, value));
    state.wipe = clamped;
    frame.style.setProperty("--wipe", `${clamped}%`);
    range.value = String(clamped);
    rangeOut.textContent = `${Math.round(clamped)}%`;
  };

  const fromPointer = (event) => {
    if (!frameRect) return;
    setWipe(((event.clientX - frameRect.left) / frameRect.width) * 100);
  };

  frame.addEventListener("pointerdown", (event) => {
    dragging = true;
    frameRect = frame.getBoundingClientRect();
    try { frame.setPointerCapture(event.pointerId); } catch {}
    fromPointer(event);
  });
  frame.addEventListener("pointermove", (event) => {
    if (dragging) fromPointer(event);
  });

  const stop = () => {
    dragging = false;
    frameRect = null;
  };

  frame.addEventListener("pointerup", stop);
  frame.addEventListener("pointercancel", stop);
  range.addEventListener("input", () => setWipe(Number(range.value)));
  setWipe(50);

  let target = null;

  const paintTarget = (slot) => {
    for (const key of ["a", "b"]) {
      triggers[key].setAttribute("aria-expanded", key === slot ? "true" : "false");
      triggers[key].closest(".cmp-slot").classList.toggle("is-target", key === slot);
    }
    if (slot) bar.setAttribute("data-open", "");
    else bar.removeAttribute("data-open");
  };

  const place = () => {
    if (!target || shelf.hidden) return;
    const barRect = bar.getBoundingClientRect();
    const rect = triggers[target].getBoundingClientRect();
    const center = rect.left - barRect.left + rect.width / 2;
    shelf.style.setProperty("--caret", `${center - 12}px`);

    const head = shelf.querySelector(".cmp-shelf-head").getBoundingClientRect().height;
    const foot = shelf.querySelector(".cmp-foot").getBoundingClientRect().height;
    const available = Math.max(180, window.innerHeight - shelf.getBoundingClientRect().top - head - foot - 56);
    shelf.querySelector(".cmp-grid").style.maxHeight = `${Math.round(available)}px`;
    updateMore();
  };

  const updateCards = () => {
    for (const card of cards) {
      const name = card.dataset.name;
      const flags = `${name === state.a ? "A" : ""}${name === state.b ? "B" : ""}`;
      let badge = card.querySelector(".cmp-badge");
      if (!flags) {
        badge?.remove();
      } else if (badge) {
        badge.textContent = flags;
      } else {
        card.insertAdjacentHTML("beforeend", `<span class="cmp-badge">${flags}</span>`);
      }
      const current = name === state[target];
      card.classList.toggle("is-current", current);
      card.setAttribute("aria-current", current ? "true" : "false");
    }
  };

  const paintShelf = () => {
    if (!target) return;
    shelf.setAttribute("aria-label", `Choose a look for ${target.toUpperCase()}`);
    chip.textContent = target.toUpperCase();
    targetName.textContent = state[target];
    updateCards();
  };

  const focusCurrent = () => {
    if (!target) return;
    const card = cards.find((item) => item.dataset.name === state[target]) || cards[0];
    card.focus({ preventScroll: true });
    card.scrollIntoView({ block: "nearest" });
  };

  const close = ({ focus = false } = {}) => {
    if (!target) return;
    const last = target;
    shelf.hidden = true;
    shelf.removeAttribute("data-ready");
    target = null;
    paintTarget(null);
    if (focus) triggers[last]?.focus({ preventScroll: true });
  };

  const choose = (name) => {
    const slot = target;
    if (!slot) return;
    close();
    state[slot] = name;
    applyState({ url: true });
    triggers[slot].focus({ preventScroll: true });
  };

  const columns = () => {
    const grid = shelf.querySelector(".cmp-grid");
    if (!grid) return 1;
    return getComputedStyle(grid).gridTemplateColumns.split(" ").filter(Boolean).length;
  };

  const move = (index, step) => {
    if (!step) return;
    const next = index + step;
    if (next >= 0 && next < cards.length) {
      cards[next].focus();
      return;
    }
    if (Math.abs(step) === 1) return;
    const cols = columns();
    const col = index % cols;
    const row = Math.floor(index / cols) + Math.sign(step);
    const rows = Math.ceil(cards.length / cols);
    const targetIndex = Math.max(0, Math.min(rows - 1, row)) * cols + col;
    if (targetIndex < cards.length) cards[targetIndex].focus();
  };

  const open = (slot) => {
    if (target) {
      target = slot;
      paintTarget(slot);
      paintShelf();
      place();
      focusCurrent();
      return;
    }

    target = slot;
    paintTarget(slot);
    shelf.hidden = false;
    paintShelf();
    place();
    requestAnimationFrame(() => {
      shelf.setAttribute("data-ready", "");
      focusCurrent();
    });
  };

  cards.forEach((card) => {
    card.addEventListener("click", () => choose(card.dataset.name));
  });

  triggers.a.addEventListener("click", () => {
    if (target === "a") close({ focus: true });
    else open("a");
  });
  triggers.b.addEventListener("click", () => {
    if (target === "b") close({ focus: true });
    else open("b");
  });

  closeButton.addEventListener("click", () => close({ focus: true }));

  shelf.addEventListener("keydown", (event) => {
    const index = cards.indexOf(document.activeElement);
    if (event.key === "Escape") {
      event.preventDefault();
      event.stopPropagation();
      close({ focus: true });
    } else if (index < 0) {
      return;
    } else if (event.key === "ArrowRight") {
      event.preventDefault();
      event.stopPropagation();
      move(index, 1);
    } else if (event.key === "ArrowLeft") {
      event.preventDefault();
      event.stopPropagation();
      move(index, -1);
    } else if (event.key === "ArrowDown") {
      event.preventDefault();
      event.stopPropagation();
      move(index, columns());
    } else if (event.key === "ArrowUp") {
      event.preventDefault();
      event.stopPropagation();
      move(index, -columns());
    } else if (event.key === "Home") {
      event.preventDefault();
      event.stopPropagation();
      cards[0].focus();
    } else if (event.key === "End") {
      event.preventDefault();
      event.stopPropagation();
      cards[cards.length - 1].focus();
    }
  });

  document.addEventListener("pointerdown", (event) => {
    if (!target) return;
    if (event.target.closest(".cmp-shelf") || event.target.closest(".cmp-trigger")) return;
    close();
  });

  window.addEventListener("resize", place);

  swap.addEventListener("click", () => {
    const a = state.a;
    state.a = state.b;
    state.b = a;
    close();
    applyState({ url: true });
  });

  for (const button of scrollButtons) {
    button.addEventListener("click", () => {
      state.scroll = button.dataset.scroll;
      applyState({ url: true });
    });
  }

  applyState();
})();
