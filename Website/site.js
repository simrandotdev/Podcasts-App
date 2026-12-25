// Paste the App Store link here at launch. Every "Coming soon" label becomes a download link.
const APP_STORE_URL = "";

// Every page reads and works without this file.
const $$ = (selector, root = document) => [...root.querySelectorAll(selector)];
const calm = matchMedia("(prefers-reduced-motion: reduce)");

if (APP_STORE_URL) {
  for (const label of $$(".store")) {
    const link = document.createElement("a");
    link.className = label.className;
    link.href = APP_STORE_URL;
    link.textContent = "Download on the App Store";
    label.replaceWith(link);
  }
}

/** Runs `enter(element)` when an element comes into view, once unless `repeat`. */
function onView(elements, options, enter, repeat = false) {
  const observer = new IntersectionObserver((entries) => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue;
      enter(entry.target);
      if (!repeat) observer.unobserve(entry.target);
    }
  }, options);
  elements.forEach((element) => observer.observe(element));
}

/** Fills a small canvas with radio static. CSS stretches it. */
function drawStatic(canvas) {
  const context = canvas.getContext("2d");
  const image = context.createImageData(canvas.width, canvas.height);
  const pixels = new Uint32Array(image.data.buffer);
  for (let i = 0; i < pixels.length; i++) {
    const v = Math.random() * 235 | 0;
    pixels[i] = 0xff000000 | v << 16 | v << 8 | v;
  }
  context.putImageData(image, 0, 0);
}

// MARK: The radio

const hero = document.querySelector(".hero");
if (hero) {
  const SHOWS = [
    // Tone is the player's background for the show, which the app takes from its cover.
    { key: "night", name: "Night Signal", episode: "The Numbers Station", tone: "#151a45" },
    { key: "deep", name: "Long Way Down", episode: "What the Trench Heard", tone: "#113d45" },
    { key: "mach", name: "Small Machines", episode: "A Clock With No Hands", tone: "#453711" },
    { key: "draft", name: "Second Draft", episode: "Kill the First Chapter", tone: "#451411" },
    { key: "table", name: "Kitchen Table", episode: "Too Many Cooks", tone: "#452119" },
    { key: "half", name: "Half Life", episode: "A Very Slow Explosion", tone: "#2e2645" },
    { key: "grass", name: "Tall Grass", episode: "Listening to Fences", tone: "#114534" },
    { key: "route", name: "Off Route", episode: "The Last Ferry North", tone: "#112045" },
  ];
  const TICKS = SHOWS.length * 12 + 1;
  const phone = hero.querySelector(".phone");
  const noise = phone.querySelector("canvas");
  const dial = hero.querySelector(".dial");
  const input = dial.querySelector("input");
  const [title, detail] = [hero.querySelector(".readout b"), hero.querySelector(".readout span")];
  const ticks = Array.from({ length: TICKS }, (_, i) => {
    const tick = document.createElement("i");
    if (i % 12 === 6) tick.className = "tall";
    return tick;
  });
  dial.querySelector(".ticks").append(...ticks);
  const buttons = SHOWS.map((show, i) => {
    const button = document.createElement("button");
    button.type = "button";
    button.textContent = i + 1;
    button.setAttribute("aria-label", `Preset ${i + 1}, ${show.name}`);
    button.addEventListener("click", () => glide(center(i)));
    return button;
  });
  hero.querySelector(".presets").append(...buttons);
  // The first show is in the page. The others load once everything else has.
  const screens = [phone.querySelector("img")];
  const loadScreens = () => SHOWS.slice(1).forEach((show) => {
    const image = new Image(660, 1435);
    image.alt = "";
    image.src = `images/screens/player-${show.key}.webp`;
    noise.before(image);
    screens.push(image);
    if (screens.length === SHOWS.length) tune(value);
  });
  document.readyState === "complete" ? loadScreens() : addEventListener("load", loadScreens);

  const center = (i) => i + 0.5;
  let value = center(0), tuned = -1, gliding = 0, hiss = 0;

  function animateStatic() {
    if (!hiss) return;
    drawStatic(noise);
    setTimeout(() => requestAnimationFrame(animateStatic), 45);
  }

  /** Moves the needle. Whole numbers fall halfway between shows, where there's only static. */
  function tune(next) {
    value = Math.min(Math.max(next, 0.02), SHOWS.length - 0.02);
    const index = Math.floor(value), show = SHOWS[index];
    const drift = Math.abs(value - center(index)) * 2;
    const wasSilent = !hiss;
    hiss = Math.max(0, (drift - 0.25) / 0.75);
    noise.style.opacity = calm.matches ? 0 : hiss * 0.9;
    if (hiss && wasSilent && !calm.matches) animateStatic();

    dial.style.setProperty("--at", `${value / SHOWS.length * 100}%`);
    const at = value / SHOWS.length * (TICKS - 1);
    ticks.forEach((tick, i) => {
      tick.classList.toggle("past", i < at);
      const near = Math.max(0, 1 - Math.abs(i - at) / 5);
      tick.style.setProperty("--s", (1 + near * near * 0.55).toFixed(3));
    });
    input.value = value * 100;
    if (index !== tuned) {
      tuned = index;
      hero.style.setProperty("--tone", show.tone);
      title.textContent = show.name;
      detail.textContent = show.episode;
      input.setAttribute("aria-valuetext", `${show.name}, ${show.episode}`);
      buttons.forEach((button, i) => button.setAttribute("aria-pressed", i === index));
    }
    screens.forEach((screen, i) => screen.classList.toggle("now", i === index));
  }

  function glide(target, duration = 650) {
    cancelAnimationFrame(gliding);
    if (calm.matches) return tune(target);
    const from = value, start = performance.now();
    const step = (now) => {
      const t = Math.min(Math.max((now - start) / duration, 0), 1);
      tune(from + (target - from) * (1 - (1 - t) ** 3));
      if (t < 1) gliding = requestAnimationFrame(step);
    };
    gliding = requestAnimationFrame(step);
  }

  input.addEventListener("input", () => { cancelAnimationFrame(gliding); tune(input.value / 100); });
  input.addEventListener("change", () => glide(center(Math.floor(value)), 380));
  input.addEventListener("keydown", (event) => {
    const step = { ArrowLeft: -1, ArrowDown: -1, ArrowRight: 1, ArrowUp: 1 }[event.key];
    const target = step ? tuned + step : { Home: 0, End: SHOWS.length - 1 }[event.key];
    if (target === undefined) return;
    event.preventDefault();
    if (SHOWS[target]) glide(center(target), 300);
  });

  tune(center(0));
  if (!calm.matches) { tune(0.02); setTimeout(() => glide(center(0), 1100), 500); }
}

// MARK: The tour's phone and preset buttons

const steps = $$(".step");
if (steps.length) {
  const pictures = $$(".stage picture");
  const keys = steps.map((step, i) => {
    const key = document.createElement("button");
    key.type = "button";
    key.textContent = i + 1;
    key.setAttribute("aria-label", step.querySelector("h3").textContent);
    key.addEventListener("click", () => step.scrollIntoView({ block: "center", behavior: calm.matches ? "auto" : "smooth" }));
    return key;
  });
  document.querySelector(".keys").append(...keys);
  const show = (step) => {
    steps.forEach((other, i) => {
      other.classList.toggle("now", other === step);
      keys[i].setAttribute("aria-pressed", other === step);
    });
    pictures.forEach((picture) => picture.classList.toggle("now", picture.dataset.screen === step.id));
  };
  show(steps[0]);
  onView(steps, { rootMargin: "-48% 0px -48% 0px" }, show, true);
}

// MARK: A year of listening, with made-up numbers

const heat = document.querySelector(".heat");
if (heat) {
  const WEEKS = 53, today = new Date();
  let seed = 11, sum = 0;
  const random = () => (seed = seed * 16807 % 2147483647) / 2147483647;
  const readout = document.querySelector(".under output");
  const cells = [];
  for (let week = 0; week < WEEKS; week++) {
    const season = 0.4 + 0.25 * Math.sin(week / 6) + week / WEEKS * 0.25;
    for (let day = 0; day < 7; day++) {
      const date = new Date(today.getFullYear(), today.getMonth(), today.getDate() - today.getDay() + day - (WEEKS - 1 - week) * 7);
      const listened = random() < season, long = random();
      const cell = document.createElement("i");
      cell.style.setProperty("--w", week);
      if (week < WEEKS - 26) cell.classList.add("early");
      if (date > today) {
        cell.className = "none";
      } else {
        // The app's own bands: 1, 15, 30 and 60 minutes.
        const minutes = listened ? Math.round(4 + long * long * 82) : 0;
        const level = [1, 15, 30, 60].filter((least) => minutes >= least).length;
        sum += minutes;
        cell.style.setProperty("--c", `var(--h${level})`);
        cell.dataset.label = `${date.toLocaleDateString("en", { weekday: "long", month: "long", day: "numeric" })}: ${minutes ? `${minutes} min` : "no listening"}`;
      }
      cells.push(cell);
    }
  }
  heat.append(...cells);
  document.querySelector(".total").textContent = sum.toLocaleString("en");

  let picked;
  const pick = (cell) => {
    if (!cell?.dataset?.label || cell === picked) return;
    picked?.classList.remove("on");
    (picked = cell).classList.add("on");
    readout.textContent = cell.dataset.label;
  };
  const follow = (event) => pick(document.elementFromPoint(event.clientX, event.clientY));
  heat.addEventListener("pointermove", follow);
  heat.addEventListener("pointerdown", follow);
  if (!calm.matches) {
    heat.classList.add("wait");
    onView([heat], { threshold: 0.25 }, () => {
      heat.classList.remove("wait");
      setTimeout(() => heat.classList.add("ready"), 1200);
    });
  }
}

// MARK: Switches that don't turn on

const answer = document.querySelector(".signs p");
$$(".signs button").forEach((button) => button.addEventListener("click", () => {
  button.classList.remove("try");
  void button.offsetWidth; // restarts the animation
  button.classList.add("try");
  answer.textContent = button.dataset.answer;
}));

onView($$(".finale"), { threshold: 0.3 }, (element) => element.classList.add("in"));

// Marks the current section in a page's table of contents.
const links = new Map($$(".contents a").map((link) => [link.hash.slice(1), link]));
onView($$(".prose section[id]"), { rootMargin: "-15% 0px -75% 0px" }, (section) => {
  links.forEach((link, id) => link.classList.toggle("now", id === section.id));
}, true);

const lost = document.querySelector(".lost canvas");
if (lost) {
  drawStatic(lost);
  if (!calm.matches) setInterval(() => drawStatic(lost), 90);
}
