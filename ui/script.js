const container = document.querySelector(".tablet-wrapper");
const iframe = document.querySelector("iframe");

window.addEventListener("message", function (event) {
  const item = event.data;

  if (item.type === "ui") {
    if (item.status === true) {
      // OPENEN

      // Checken of de iframe al de juiste URL heeft.
      // Zo niet (of als hij leeg is), vul hem dan in met de URL uit config.lua
      // 'item.url' komt vanuit je client.lua
      if (item.url && iframe.src !== item.url) {
        iframe.src = item.url;
      }

      container.style.display = "flex";

      setTimeout(() => {
        container.classList.add("active");
      }, 10);
    } else {
      // SLUITEN
      container.classList.remove("active");
      setTimeout(() => {
        container.style.display = "none";
      }, 500);
    }
  }
});

// --- SLUITEN MET ESCAPE TOETS ---
document.onkeyup = function (data) {
  if (data.key === "Escape") {
    // Stuur bericht terug naar Lua om de NUI focus weg te halen en animatie te stoppen
    fetch(`https://${GetParentResourceName()}/closeTablet`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json; charset=UTF-8",
      },
      body: JSON.stringify({}),
    });
  }
};
