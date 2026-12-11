const supportedCardsTable = document.querySelector("#supported-cards");
const supportedCardsStatus = document.querySelector("#supported-card-status");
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

  try {
    const response = await fetch("./cards.json");
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    supportedCardGroups = await response.json();
  } catch {
    supportedCardsFailed = true;
  }

  renderSupportedCards();
}

document.addEventListener("site-language-change", renderSupportedCards);
loadSupportedCards();
