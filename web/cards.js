const supportedCardsTable = document.querySelector("#supported-cards");
const supportedCardsStatus = document.querySelector("#supported-card-status");
const mainCardsURL = "https://raw.githubusercontent.com/rs6-41/TransitICScanner/main/web/cards.json";
let supportedCardGroups;
let supportedCardsFailed = false;

function renderSupportedCards() {
  if (!supportedCardGroups) {
    supportedCardsStatus.textContent = supportedCardsFailed
      ? siteText("cards-error", "対応カードの一覧を読み込めませんでした。下のリンクから対応状況を確認できます。")
      : siteText("cards-loading", "対応カードを読み込んでいます。");
    return;
  }

  const rows = document.createDocumentFragment();
  const language = document.documentElement.lang.split("-")[0];
  const separator = language === "ja" || language === "zh" ? "、" : ", ";

  for (const { region, cards } of supportedCardGroups) {
    const row = document.createElement("tr");
    const heading = document.createElement("th");
    const cell = document.createElement("td");

    heading.scope = "row";
    heading.textContent = siteText(region);
    cell.textContent = cards.map((card) => siteText(card)).join(separator);
    row.append(heading, cell);
    rows.append(row);
  }

  supportedCardsTable.tBodies[0].replaceChildren(rows);
  supportedCardsTable.hidden = false;
  supportedCardsStatus.textContent = "";
}

async function loadSupportedCards() {
  renderSupportedCards();

  for (const url of [mainCardsURL, "./cards.json"]) {
    try {
      const options = url === mainCardsURL ? { signal: AbortSignal.timeout(3000) } : {};
      const response = await fetch(url, options);
      if (!response.ok) continue;

      const groups = await response.json();
      if (!Array.isArray(groups) || !groups.every((group) =>
        typeof group?.region === "string" &&
        Array.isArray(group.cards) &&
        group.cards.every((card) => typeof card === "string")
      )) continue;

      supportedCardGroups = groups;
      break;
    } catch {
      continue;
    }
  }

  supportedCardsFailed = !supportedCardGroups;
  renderSupportedCards();
}

document.addEventListener("site-language-change", renderSupportedCards);
loadSupportedCards();
