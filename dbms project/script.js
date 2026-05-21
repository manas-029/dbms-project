const records = [
  { platform: "SocialHub", data: "Photos and profile details", consent: "Expired", retention: "18 months", risk: "High", status: "Review now" },
  { platform: "ShopEase", data: "Address and purchase history", consent: "Active", retention: "24 months", risk: "Medium", status: "Monitor" },
  { platform: "LearnStack", data: "Email and learning activity", consent: "Active", retention: "12 months", risk: "Low", status: "Compliant" },
  { platform: "PayLink", data: "Mobile number and payment logs", consent: "Expired", retention: "36 months", risk: "High", status: "Deletion advised" },
  { platform: "FitTrack", data: "Health activity metrics", consent: "Active", retention: "30 months", risk: "High", status: "Restrict sharing" },
  { platform: "CloudBox", data: "Documents and file metadata", consent: "Active", retention: "20 months", risk: "Medium", status: "Monitor" },
  { platform: "StreamNow", data: "Watch history", consent: "Revoked", retention: "10 months", risk: "Low", status: "Archive" }
];

const requests = [
  { platform: "PayLink", reason: "High risk exposure", priority: "High", state: "Pending verification" },
  { platform: "SocialHub", reason: "Consent expired", priority: "High", state: "Request submitted" },
  { platform: "StreamNow", reason: "Data no longer required", priority: "Low", state: "Completed" }
];

const table = document.querySelector("#recordTable");
const searchInput = document.querySelector("#searchInput");
const riskFilter = document.querySelector("#riskFilter");
const timeline = document.querySelector("#requestTimeline");
const requestForm = document.querySelector("#requestForm");
const themeToggle = document.querySelector("#themeToggle");

function riskClass(risk) {
  return risk.toLowerCase();
}

function renderRecords() {
  if (!table || !searchInput || !riskFilter) return;

  const query = searchInput.value.trim().toLowerCase();
  const selectedRisk = riskFilter.value;

  const visibleRecords = records.filter((record) => {
    const matchesQuery = `${record.platform} ${record.data}`.toLowerCase().includes(query);
    const matchesRisk = selectedRisk === "all" || record.risk === selectedRisk;
    return matchesQuery && matchesRisk;
  });

  table.innerHTML = visibleRecords.map((record) => `
    <tr>
      <td><strong>${record.platform}</strong></td>
      <td>${record.data}</td>
      <td>${record.consent}</td>
      <td>${record.retention}</td>
      <td><span class="pill ${riskClass(record.risk)}">${record.risk}</span></td>
      <td>${record.status}</td>
    </tr>
  `).join("");
}

function renderRequests() {
  if (!timeline) return;

  timeline.innerHTML = requests.map((request) => `
    <article class="timeline-item">
      <span class="dot" aria-hidden="true"></span>
      <div>
        <strong>${request.platform}</strong>
        <div>${request.reason} | ${request.state}</div>
      </div>
      <span class="pill ${riskClass(request.priority)}">${request.priority}</span>
    </article>
  `).join("");
}

if (searchInput && riskFilter) {
  searchInput.addEventListener("input", renderRecords);
  riskFilter.addEventListener("change", renderRecords);
}

if (requestForm) {
  requestForm.addEventListener("submit", (event) => {
    event.preventDefault();
    const formData = new FormData(requestForm);
    requests.unshift({
      platform: formData.get("platform"),
      reason: formData.get("reason"),
      priority: formData.get("priority"),
      state: "New request"
    });
    requestForm.reset();
    renderRequests();
  });
}

if (themeToggle) {
  themeToggle.addEventListener("click", () => {
    const nextTheme = document.documentElement.dataset.theme === "dark" ? "" : "dark";
    document.documentElement.dataset.theme = nextTheme;
  });
}

renderRecords();
renderRequests();
