const languagePicker = document.querySelector("#site-language");
const languageLabel = document.querySelector("#site-language-label");
const languageMenu = document.querySelector("#site-language-list");
const languageOptions = Array.from(languageMenu.querySelectorAll("[data-language]"));
const deviceScreenshots = Array.from(document.querySelectorAll("[data-screenshot]"));
const appStoreBadge = document.querySelector("#app-store-badge");
const appStoreBadgeURL = new URL(appStoreBadge.src);
const appStoreBadgeLocales = new Map([
  ["ja", "ja-jp"],
  ["en", "en-us"],
  ["zh-Hans", "zh-cn"],
  ["zh-Hant", "zh-tw"],
  ["es", "es-es"],
  ["fr", "fr-fr"],
  ["id", "id-id"],
  ["ko", "ko-kr"],
]);
const defaultLanguage = document.documentElement.lang;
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

function screenshotPath(language, device) {
  return `assets/screenshots/${language}/${device}.png`;
}

for (const screenshot of deviceScreenshots) {
  screenshot.addEventListener("error", () => {
    const fallback = screenshotPath(defaultLanguage, screenshot.dataset.screenshot);
    if (screenshot.getAttribute("src") !== fallback) screenshot.src = fallback;
  });
}

function applySiteLanguage(language) {
  activeLanguage = language;
  document.documentElement.lang = language;
  const badgeURL = new URL(appStoreBadgeURL);
  badgeURL.pathname = badgeURL.pathname.replace(/[^/]+$/, appStoreBadgeLocales.get(language) ?? "ja-jp");
  appStoreBadge.src = badgeURL.href;
  for (const screenshot of deviceScreenshots) {
    screenshot.src = screenshotPath(language, screenshot.dataset.screenshot);
  }
  for (const option of languageOptions) {
    const isCurrent = option.dataset.language === language;
    option.toggleAttribute("data-current", isCurrent);
    if (isCurrent) {
      option.setAttribute("aria-current", "true");
      languageLabel.textContent = option.textContent.trim();
      languageLabel.lang = language;
    } else {
      option.removeAttribute("aria-current");
    }
  }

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

function resolveSiteLanguage(value, availableLanguages) {
  if (!value) return undefined;

  try {
    const locale = new Intl.Locale(value);
    const language = locale.language === "zh"
      ? `zh-${locale.maximize().script}`
      : locale.language;
    return availableLanguages.find((available) => available === locale.baseName || available === language);
  } catch {
    return undefined;
  }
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

    const availableLanguages = languageOptions.map((option) => option.dataset.language)
      .filter((language) => languages.includes(language));
    for (const option of languageOptions) {
      option.closest("li").hidden = !availableLanguages.includes(option.dataset.language);
    }
    const requestedLanguage = new URL(location.href).searchParams.get("lang");
    const linkedLanguage = resolveSiteLanguage(requestedLanguage, availableLanguages);
    const browserLanguage = resolveSiteLanguage(navigator.language, availableLanguages);
    const fallbackLanguage = availableLanguages.includes("en") ? "en" : defaultLanguage;
    applySiteLanguage(linkedLanguage ?? browserLanguage ?? fallbackLanguage);
    languagePicker.disabled = availableLanguages.length < 2;
  } catch (error) {
    console.warn("Could not load site translations", error);
  }
}

function setLanguageMenuOpen(isOpen) {
  languageMenu.hidden = !isOpen;
  languagePicker.setAttribute("aria-expanded", String(isOpen));
}

languagePicker.addEventListener("click", () => {
  setLanguageMenuOpen(languageMenu.hidden);
});

languageMenu.addEventListener("click", (event) => {
  const option = event.target.closest("[data-language]");
  if (!option) return;

  applySiteLanguage(option.dataset.language);
  const url = new URL(location.href);
  url.searchParams.set("lang", activeLanguage);
  history.replaceState(history.state, "", url);
  setLanguageMenuOpen(false);
  languagePicker.focus();
});

for (const eventName of ["click", "focusin"]) {
  document.addEventListener(eventName, (event) => {
    if (!languagePicker.contains(event.target) && !languageMenu.contains(event.target)) {
      setLanguageMenuOpen(false);
    }
  });
}

document.addEventListener("keydown", (event) => {
  if (event.key !== "Escape" || languageMenu.hidden) return;
  event.preventDefault();
  setLanguageMenuOpen(false);
  languagePicker.focus();
});

loadSiteLocalization();
