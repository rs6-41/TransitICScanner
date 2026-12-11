async function loadSupportedCards() {
  const table = document.querySelector("#supported-cards");
  const status = document.querySelector("#supported-card-status");

  status.textContent = "対応カードを読み込んでいます。";

  try {
    const response = await fetch("./cards.json");
    if (!response.ok) {
      throw new Error(`HTTP ${response.status}`);
    }

    const groups = await response.json();
    const rows = document.createDocumentFragment();

    for (const { region, cards } of groups) {
      const row = document.createElement("tr");
      const heading = document.createElement("th");
      const cell = document.createElement("td");

      heading.scope = "row";
      heading.textContent = region;
      cell.textContent = cards.join("、");
      row.append(heading, cell);
      rows.append(row);
    }

    table.tBodies[0].replaceChildren(rows);
    table.hidden = false;
    status.textContent = "";
  } catch {
    status.textContent = "対応カードの一覧を読み込めませんでした。下のリンクから対応状況を確認できます。";
  }
}

loadSupportedCards();
