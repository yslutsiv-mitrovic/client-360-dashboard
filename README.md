# New Trial 360 — Client 360 Dashboard

A self-contained HTML web resource for **Dynamics 365 Contact forms** that provides a comprehensive client overview dashboard.

## Features

- **Dynamic Contact Info** — Pulls name, title, email, phone, photo, and address from the D365 Contact record in real-time
- **D3.js Gauge Charts** — Animated donut gauges for NPS, CSAT, Utilization, and Retention metrics
- **Fluent UI Icons** — Microsoft Fluent UI System Icons loaded from GitHub CDN
- **Editable Fields** — Click any data field to edit inline (green flash + toast notification on save)
- **Expandable Cases** — Case list with chevron-toggle detail panels showing priority, owner, resolution
- **Client Overview** — Industry, Account Manager, Contract Type, Renewal Date, Risk Level, Engagement Model
- **Engagement Badges** — Loyalty tier, Satisfaction level, Engagement status with progress bars
- **Activity Timeline** — Chronological feed with type icons (email, phone, meeting, task, note)
- **Segment Tags** — Horizontal pill badges for client segments
- **Upcoming Events** — Editable event list with type and date fields

## Screenshot

*(Add your screenshot here)*

## Project Structure

```
NEW TRIAL 360/
├── src/
│   └── webresources/
│       └── client360.html      # The main web resource (self-contained HTML+CSS+JS)
├── solution_package/           # D365 solution package files
│   ├── [Content_Types].xml
│   ├── customizations.xml
│   ├── solution.xml
│   └── WebResources/
├── deploy.ps1                  # PAC CLI deployment script
├── .gitignore
├── LICENSE.txt
└── README.md
```

## Installation

### Option A: Import Solution Zip (Recommended)

1. Export or download the solution zip from Releases
2. Go to [Power Apps Maker Portal](https://make.powerapps.com)
3. Select your environment
4. Navigate to **Solutions** → **Import solution**
5. Browse to the `.zip` file → **Next** → **Import**
6. After import, the web resource `new_/newtrial360/client360.html` will be available

### Option B: Manual Upload via API

1. Authenticate PAC CLI: `pac auth create --environment https://your-org.crm.dynamics.com`
2. Run: `.\deploy.ps1`

### Option C: Manual Upload via Maker Portal

1. Go to **Solutions** → open your solution
2. **Add existing** → **Web resource**
3. Upload `src/webresources/client360.html`
4. Set name to `new_/newtrial360/client360.html`
5. **Publish all customizations**

## Adding to a Contact Form

1. Open the Contact form in the form editor
2. Add a **1-column tab** or section
3. Insert a **Web resource** sub-grid/control
4. Set the web resource to `new_/newtrial360/client360.html`
5. Check **Pass record object-type code and unique identifier as parameters**
6. Set height to ~600px or as needed
7. Save and Publish the form

## Dependencies

- **D3.js v7** — Loaded from CDN (`https://d3js.org/d3.v7.min.js`)
- **Fluent UI Icons** — Loaded from GitHub raw (`https://raw.githubusercontent.com/microsoft/fluentui-system-icons/main/assets/...`)

No npm packages or build steps required — everything is self-contained in a single HTML file.

## Customization

All demo/dummy data is defined in the `DATA` object near the top of the `<script>` section in `client360.html`. You can modify:

- `DATA.metrics` — NPS, CSAT, Utilization, Retention values
- `DATA.segments` — Client segment tags
- `DATA.timeline` — Activity history entries
- `DATA.cases` — Support case records
- `DATA.events` — Upcoming events
- `DATA.clientOverview` — Overview grid items
- `DATA.talkingPoints` — Key talking points
- `DATA.recommended` — Recommended services

## License

[MIT](LICENSE.txt)
