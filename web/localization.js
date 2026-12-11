const languagePicker = document.querySelector("#site-language");
const defaultLanguage = document.documentElement.lang;
const languageStorageKey = "asiaTrainCard.siteLanguage";
const translations = new Map();
let activeLanguage = defaultLanguage;

function parseLocalizationCSV(source) {
  const rows = [];
  let row = [];
  let field = "";
  let quoted = false;
  const csv = source.replace(/^\uFEFF/, "").replace(/\r\n?/g, "\n");

  for (let index = 0; index < csv.length; index += 1) {
    const character = csv[index];
    if (character === '"' && quoted && csv[index + 1] === '"') {
      field += '"';
      index += 1;
    } else if (character === '"' && (quoted || field === "")) {
      quoted = !quoted;
    } else if (!quoted && (character === "," || character === "\n")) {
      row.push(field);
      field = "";
      if (character === "\n") {
        rows.push(row);
        row = [];
      }
    } else {
      field += character;
    }
  }

  if (quoted) throw new Error("Unclosed quoted CSV field");
  if (row.length || field) rows.push([...row, field]);
  return rows;
}

function siteText(key, fallback = key) {
  const entry = translations.get(key);
  return entry?.get(activeLanguage) || entry?.get(defaultLanguage) || fallback;
}

function applySiteLanguage(language) {
  activeLanguage = language;
  document.documentElement.lang = language;
  languagePicker.value = language;

  for (const element of document.querySelectorAll("[data-i18n]")) {
    const key = element.dataset.i18n;
    const lines = siteText(key, element.textContent).split("\n");
    element.textContent = lines[0];
    for (const line of lines.slice(1)) {
      const breakElement = document.createElement("br");
      if (key === "hero-description") breakElement.className = "desktop-break";
      element.append(breakElement, ` ${line}`);
    }
  }

  for (const attribute of ["alt", "content", "aria-label"]) {
    for (const element of document.querySelectorAll(`[data-i18n-${attribute}]`)) {
      const key = element.getAttribute(`data-i18n-${attribute}`);
      element.setAttribute(attribute, siteText(key, element.getAttribute(attribute)));
    }
  }

  document.dispatchEvent(new Event("site-language-change"));
}

async function loadSiteLocalization() {
  try {
    const response = await fetch("./localization.csv");
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    const [[keyColumn, ...languages], ...rows] = parseLocalizationCSV(await response.text());
    if (keyColumn !== "key" || !languages.includes(defaultLanguage)) {
      throw new Error("Invalid localization CSV header");
    }

    for (const [key, ...values] of rows) {
      if (key) translations.set(key, new Map(languages.map((language, index) => [language, values[index]])));
    }

    const options = Array.from(languagePicker.options).filter((option) => languages.includes(option.value));
    if (options.length < 2) return;
    languagePicker.replaceChildren(...options);

    let savedLanguage;
    try {
      savedLanguage = localStorage.getItem(languageStorageKey);
    } catch {
      savedLanguage = defaultLanguage;
    }

    applySiteLanguage(options.some((option) => option.value === savedLanguage) ? savedLanguage : defaultLanguage);
    languagePicker.disabled = false;
  } catch (error) {
    console.warn("Could not load site translations", error);
  }
}

languagePicker.addEventListener("change", () => {
  applySiteLanguage(languagePicker.value);
  try {
    localStorage.setItem(languageStorageKey, languagePicker.value);
  } catch {
    return;
  }
});

loadSiteLocalization();
