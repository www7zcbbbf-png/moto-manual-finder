<!DOCTYPE html>
<html lang="pl">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0">
  <meta name="apple-mobile-web-app-capable" content="yes">
  <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
  <meta name="apple-mobile-web-app-title" content="MotoManual">
  <meta name="theme-color" content="#1c1f26">
  <link rel="manifest" href="./manifest.webmanifest">
  <link rel="apple-touch-icon" sizes="180x180" href="./apple-touch-icon.png">
  <title>MotoManual Finder</title>
  <style>
    * { box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
      background: #111317;
      color: #f0f2f5;
      margin: 0;
      padding: 20px;
      display: flex;
      justify-content: center;
    }
    .app {
      width: 100%;
      max-width: 460px;
      background: #1c1f26;
      padding: 22px;
      border-radius: 18px;
      box-shadow: 0 10px 30px rgba(0,0,0,0.4);
    }
    h1 { font-size: 1.35rem; margin: 0 0 6px; }
    p.sub { color: #9aa3b2; font-size: 0.9rem; margin: 0 0 16px; }
    .segmented {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 6px;
      background: #12141a;
      padding: 4px;
      border-radius: 12px;
      border: 1px solid #303542;
      margin-bottom: 12px;
    }
    .segmented button {
      padding: 10px;
      border: none;
      border-radius: 9px;
      background: transparent;
      color: #aeb6c4;
      font-size: 0.95rem;
      font-weight: 600;
      cursor: pointer;
    }
    .segmented button.active { background: #f97316; color: #fff; }
    label { display: block; font-size: 0.8rem; color: #aeb6c4; margin: 12px 0 5px; }
    input {
      width: 100%;
      padding: 13px 14px;
      border-radius: 12px;
      border: 1px solid #303542;
      background: #12141a;
      color: #fff;
      font-size: 1rem;
    }
    input:focus { outline: none; border-color: #f97316; }
    .hint-note { font-size: 0.76rem; color: #9aa3b2; margin-top: 5px; }
    .chips { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 8px; }
    .chip {
      border: 1px solid #323746;
      background: #252933;
      color: #d6dce6;
      font-size: 0.78rem;
      padding: 5px 10px;
      border-radius: 999px;
      cursor: pointer;
    }
    .chip:hover { border-color: #f97316; }
    .chip.selected {
      background: #f97316;
      border-color: #f97316;
      color: #fff;
      font-weight: 600;
    }
    button.main {
      width: 100%;
      margin-top: 18px;
      padding: 14px;
      border: none;
      border-radius: 12px;
      background: #f97316;
      color: #fff;
      font-size: 1rem;
      font-weight: 600;
      cursor: pointer;
    }
    .results { margin-top: 20px; display: none; flex-direction: column; gap: 10px; }
    .card {
      display: block;
      text-decoration: none;
      background: #252933;
      border: 1px solid #323746;
      border-radius: 12px;
      padding: 13px 14px;
      color: #f0f2f5;
    }
    .card strong { display: block; font-size: 0.95rem; color: #fb923c; margin-bottom: 3px; }
    .card span { font-size: 0.82rem; color: #aeb6c4; }
    .history-section { margin-top: 24px; padding-top: 16px; border-top: 1px solid #2e3340; }
    .history-head {
      display: flex;
      justify-content: space-between;
      align-items: center;
      gap: 8px;
      flex-wrap: wrap;
      margin-bottom: 10px;
    }
    .history-head h2 { font-size: 0.95rem; margin: 0; color: #e2e8f0; }
    .history-actions { display: flex; gap: 6px; flex-wrap: wrap; }
    .mini-btn {
      background: #252933;
      border: 1px solid #323746;
      color: #d6dce6;
      font-size: 0.76rem;
      padding: 5px 9px;
      border-radius: 8px;
      cursor: pointer;
    }
    .mini-btn:hover { border-color: #f97316; }
    .clear-btn {
      background: transparent;
      border: none;
      color: #9aa3b2;
      font-size: 0.78rem;
      cursor: pointer;
      text-decoration: underline;
      padding: 4px 2px;
    }
    .status-msg { min-height: 18px; font-size: 0.78rem; color: #fb923c; margin-bottom: 8px; }
    .history-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
    @media (max-width: 440px) { .history-grid { grid-template-columns: 1fr; } }
    .history-col h3 { font-size: 0.82rem; color: #fb923c; margin: 0 0 8px; }
    .history-list { display: flex; flex-direction: column; gap: 6px; }
    .history-item {
      text-align: left;
      background: #14171d;
      border: 1px solid #2b303d;
      border-radius: 10px;
      padding: 9px 11px;
      color: #e2e8f0;
      font-size: 0.84rem;
      cursor: pointer;
    }
    .history-item small { display: block; color: #9aa3b2; font-size: 0.74rem; }
    .empty { color: #6b7280; font-size: 0.8rem; font-style: italic; }
  </style>
</head>
<body>
  <div class="app">
    <h1>🔧 MotoManual Finder</h1>
    <p class="sub">Marka → Rocznik → Model (1990–2026)</p>

    <div class="segmented" role="tablist" aria-label="Typ pojazdu">
      <button type="button" id="btn-moto" class="active" onclick="setVehicleType('moto')">🏍️ Motocykl</button>
      <button type="button" id="btn-quad" onclick="setVehicleType('quad')">🛞 Quad / ATV</button>
    </div>

    <!-- 1. MARKA -->
    <label for="brand">1. Marka</label>
    <input id="brand" type="text" list="brand-list" placeholder="np. Suzuki, Yamaha, Honda" oninput="onBrandInput()">
    <datalist id="brand-list"></datalist>
    <div class="chips" id="brand-chips"></div>

    <!-- 2. ROCZNIK -->
    <label for="year">2. Rocznik (1990–2026)</label>
    <input id="year" type="number" list="year-list" placeholder="np. 2006" min="1990" max="2026" oninput="onYearInput()">
    <datalist id="year-list"></datalist>
    <div class="chips" id="year-chips"></div>

    <!-- 3. MODEL -->
    <label for="model">3. Model (dostępne dla wybranej marki i rocznika)</label>
    <input id="model" type="text" list="model-list" placeholder="Najpierw wybierz markę i rocznik" oninput="onModelInput()">
    <datalist id="model-list"></datalist>
    <div class="chips" id="model-chips"></div>
    <div class="hint-note" id="model-note">Wybierz markę oraz rocznik, aby zawęzić listę modeli.</div>

    <!-- OPCJONALNA GENERACJA -->
    <label for="gen-chips">Kod generacji / podwozia (jeśli pasuje)</label>
    <div class="chips" id="gen-chips"></div>

    <button class="main" type="button" onclick="generateLinks()">Generuj linki wyszukiwania</button>

    <div class="results" id="results"></div>

    <section class="history-section">
      <div class="history-head">
        <h2>Ostatnie wyszukiwania</h2>
        <div class="history-actions">
          <button class="mini-btn" type="button" onclick="exportHistoryJson()">Eksport JSON</button>
          <button class="mini-btn" type="button" onclick="triggerImportJson()">Import JSON</button>
          <button class="clear-btn" type="button" onclick="clearHistory()">Wyczyść</button>
        </div>
      </div>
      <input id="import-file" type="file" accept=".json,application/json" style="display:none" onchange="handleImportJson(event)">
      <div class="status-msg" id="status-msg" role="status" aria-live="polite"></div>
      <div class="history-grid">
        <div class="history-col">
          <h3>🏍️ Motocykle</h3>
          <div class="history-list" id="history-moto"></div>
        </div>
        <div class="history-col">
          <h3>🛞 Quady / ATV</h3>
          <div class="history-list" id="history-quad"></div>
        </div>
      </div>
    </section>
  </div>

  <script>
    const STORAGE_KEY = "motomanual_history_v1";
    const MAX_PER_CATEGORY = 6;
    const MIN_YEAR = 1990;
    const MAX_YEAR = 2026;

    // Rozszerzony katalog (od 1990 r.) — każdy wpis ma zakres lat [from, to] i kody generacji
    const CATALOG = {
      moto: {
        "Suzuki": {
          "GSX-R600": [{ code: "SRAD", from: 1997, to: 2000 }, { code: "K1–K3", from: 2001, to: 2003 }, { code: "K4/K5", from: 2004, to: 2005 }, { code: "K6/K7", from: 2006, to: 2007 }, { code: "K8–L0", from: 2008, to: 2010 }, { code: "L1+", from: 2011, to: 2024 }],
          "GSX-R750": [{ code: "W", from: 1990, to: 1995 }, { code: "SRAD", from: 1996, to: 1999 }, { code: "K1–K3", from: 2000, to: 2003 }, { code: "K4/K5", from: 2004, to: 2005 }, { code: "K6/K7", from: 2006, to: 2007 }, { code: "K8–L0", from: 2008, to: 2010 }, { code: "L1+", from: 2011, to: 2025 }],
          "GSX-R1000": [{ code: "K1/K2", from: 2001, to: 2002 }, { code: "K3/K4", from: 2003, to: 2004 }, { code: "K5/K6", from: 2005, to: 2006 }, { code: "K7/K8", from: 2007, to: 2008 }, { code: "L0–L6", from: 2009, to: 2016 }, { code: "L7+", from: 2017, to: 2025 }],
          "GSX-1000": [{ code: "Katana/Retro", from: 1990, to: 2006 }],
          "GSX-S1000": [{ code: "GT/F/S", from: 2015, to: 2026 }],
          "GSX1300R Hayabusa": [{ code: "Gen 1", from: 1999, to: 2007 }, { code: "Gen 2", from: 2008, to: 2020 }, { code: "Gen 3", from: 2021, to: 2026 }],
          "GSF600 Bandit": [{ code: "GN77B", from: 1995, to: 2004 }],
          "GSF650 Bandit": [{ code: "WVB5/WVCJ", from: 2005, to: 2015 }],
          "GSF1200 Bandit": [{ code: "GV75A/WVA9", from: 1996, to: 2006 }],
          "GSF1250 Bandit": [{ code: "WVCH", from: 2007, to: 2016 }],
          "SV650": [{ code: "1999–2002", from: 1999, to: 2002 }, { code: "WVBY", from: 2003, to: 2015 }, { code: "WCX0/WCX1", from: 2016, to: 2025 }],
          "SV1000": [{ code: "S/N", from: 2003, to: 2007 }],
          "TL1000R": [{ code: "VT52A", from: 1998, to: 2003 }],
          "TL1000S": [{ code: "VT51A", from: 1997, to: 2001 }],
          "GSR600": [{ code: "B9", from: 2006, to: 2011 }],
          "GSR750": [{ code: "C5", from: 2011, to: 2016 }],
          "DL650 V-Strom": [{ code: "K4–L1", from: 2004, to: 2011 }, { code: "L2–L6", from: 2012, to: 2016 }, { code: "L7+", from: 2017, to: 2025 }],
          "DL1000 V-Strom": [{ code: "WVBS", from: 2002, to: 2013 }, { code: "DD", from: 2014, to: 2019 }],
          "DR650SE": [{ code: "SP46", from: 1996, to: 2026 }],
          "DR-Z400": [{ code: "E/S/SM", from: 2000, to: 2024 }]
        },
        "Yamaha": {
          "YZF-R6": [{ code: "5EB", from: 1999, to: 2002 }, { code: "RJ09", from: 2003, to: 2005 }, { code: "RJ15", from: 2006, to: 2016 }, { code: "BN6", from: 2017, to: 2020 }],
          "YZF-R1": [{ code: "4XV/5JJ", from: 1998, to: 2001 }, { code: "RN09", from: 2002, to: 2003 }, { code: "RN12", from: 2004, to: 2006 }, { code: "RN19", from: 2007, to: 2008 }, { code: "RN22", from: 2009, to: 2014 }, { code: "RN32", from: 2015, to: 2019 }, { code: "RN65", from: 2020, to: 2025 }],
          "YZF-R7": [{ code: "OW-02", from: 1999, to: 2001 }, { code: "RM39", from: 2021, to: 2026 }],
          "YZF750R": [{ code: "4HD", from: 1993, to: 1998 }],
          "FZR600": [{ code: "3HE/3RG", from: 1990, to: 1999 }],
          "FZR1000": [{ code: "3LE", from: 1990, to: 1995 }],
          "MT-07": [{ code: "RM04", from: 2014, to: 2016 }, { code: "RM17/RM18", from: 2017, to: 2020 }, { code: "RM33/RM41", from: 2021, to: 2025 }],
          "MT-09": [{ code: "RN29", from: 2014, to: 2016 }, { code: "RN43", from: 2017, to: 2020 }, { code: "RN69", from: 2021, to: 2023 }, { code: "RN82", from: 2024, to: 2026 }],
          "FZ6": [{ code: "RJ07", from: 2004, to: 2006 }, { code: "RJ14", from: 2007, to: 2010 }],
          "FZ8": [{ code: "RN25", from: 2010, to: 2016 }],
          "FZS600 Fazer": [{ code: "RJ02", from: 1998, to: 2003 }],
          "FZS1000 Fazer": [{ code: "FZ1", from: 2001, to: 2005 }],
          "TDM850": [{ code: "3VD/4TX", from: 1991, to: 2001 }],
          "TDM900": [{ code: "RN08/RN18", from: 2002, to: 2013 }],
          "XT660Z Tenere": [{ code: "DM02", from: 2008, to: 2016 }],
          "XTZ750 Super Tenere": [{ code: "3LD", from: 1990, to: 1997 }],
          "XJR1200": [{ code: "4PU", from: 1994, to: 1998 }],
          "XJR1300": [{ code: "RP02", from: 1999, to: 2006 }, { code: "RP19", from: 2007, to: 2016 }]
        },
        "Honda": {
          "CBR600F": [{ code: "F2/F3", from: 1991, to: 1998 }, { code: "F4/F4i", from: 1999, to: 2007 }],
          "CBR600RR": [{ code: "PC37", from: 2003, to: 2006 }, { code: "PC40", from: 2007, to: 2025 }],
          "CBR900RR Fireblade": [{ code: "SC28/SC33", from: 1992, to: 1999 }, { code: "SC44/SC50", from: 2000, to: 2003 }],
          "CBR1000RR": [{ code: "SC57", from: 2004, to: 2007 }, { code: "SC59", from: 2008, to: 2016 }, { code: "SC77", from: 2017, to: 2019 }, { code: "SC82", from: 2020, to: 2026 }],
          "CBR1100XX Blackbird": [{ code: "SC35", from: 1996, to: 2007 }],
          "CB600F Hornet": [{ code: "PC34", from: 1998, to: 2002 }, { code: "PC36", from: 2003, to: 2006 }, { code: "PC41", from: 2007, to: 2013 }],
          "CB900F Hornet": [{ code: "SC48", from: 2002, to: 2007 }],
          "CB650R": [{ code: "RH02", from: 2019, to: 2023 }],
          "VTR1000F FireStorm": [{ code: "SC36", from: 1997, to: 2006 }],
          "VFR750F": [{ code: "RC36", from: 1990, to: 1997 }],
          "VFR800": [{ code: "RC46", from: 1998, to: 2013 }, { code: "RC79", from: 2014, to: 2020 }],
          "XL600V Transalp": [{ code: "PD06/PD10", from: 1990, to: 1999 }],
          "XL650V Transalp": [{ code: "RD10/RD11", from: 2000, to: 2007 }],
          "XL700V Transalp": [{ code: "RD13/RD15", from: 2008, to: 2013 }],
          "XRV750 Africa Twin": [{ code: "RD04/RD07", from: 1990, to: 2003 }],
          "CRF450R": [{ code: "Gen 1", from: 2002, to: 2008 }, { code: "2009–2012", from: 2009, to: 2012 }, { code: "2013–2016", from: 2013, to: 2016 }, { code: "2017–2020", from: 2017, to: 2020 }, { code: "2021+", from: 2021, to: 2026 }],
          "NC750X": [{ code: "RC72", from: 2014, to: 2015 }, { code: "RC90", from: 2016, to: 2020 }, { code: "RH09", from: 2021, to: 2025 }]
        },
        "Kawasaki": {
          "ZX-6R": [{ code: "ZX600F/G", from: 1995, to: 1999 }, { code: "ZX600J/636", from: 2000, to: 2004 }, { code: "636 C", from: 2005, to: 2006 }, { code: "636 E/F", from: 2013, to: 2018 }, { code: "636 G", from: 2019, to: 2026 }],
          "ZX-9R": [{ code: "B/C/E/F", from: 1994, to: 2003 }],
          "ZX-10R": [{ code: "04/05", from: 2004, to: 2005 }, { code: "06/07", from: 2006, to: 2007 }, { code: "08/10", from: 2008, to: 2010 }, { code: "11–15", from: 2011, to: 2015 }, { code: "16–20", from: 2016, to: 2020 }, { code: "21+", from: 2021, to: 2026 }],
          "ZZR600": [{ code: "ZX600D/E", from: 1990, to: 2008 }],
          "ZZR1100": [{ code: "ZXT10C/D", from: 1990, to: 2001 }],
          "Z750": [{ code: "ZR750J", from: 2004, to: 2006 }, { code: "ZR750L", from: 2007, to: 2012 }],
          "Z900": [{ code: "ZR900B", from: 2017, to: 2019 }, { code: "ZR900F", from: 2020, to: 2025 }],
          "ER-6n": [{ code: "ER650A", from: 2006, to: 2008 }, { code: "ER650C", from: 2009, to: 2011 }, { code: "ER650E", from: 2012, to: 2016 }],
          "Versys 650": [{ code: "LE650A", from: 2007, to: 2009 }, { code: "LE650C", from: 2010, to: 2014 }, { code: "LE650E", from: 2015, to: 2021 }],
          "KLR650": [{ code: "Gen 1", from: 1990, to: 2007 }, { code: "Gen 2", from: 2008, to: 2018 }, { code: "Gen 3", from: 2021, to: 2026 }]
        },
        "BMW": {
          "R1100GS": [{ code: "R259", from: 1994, to: 1999 }],
          "R1150GS": [{ code: "R21", from: 1999, to: 2004 }],
          "R1200GS": [{ code: "K25", from: 2004, to: 2012 }, { code: "K50", from: 2013, to: 2018 }],
          "R1250GS": [{ code: "K50", from: 2019, to: 2023 }],
          "F650GS": [{ code: "R13", from: 2000, to: 2007 }],
          "F800GS": [{ code: "K72", from: 2008, to: 2018 }],
          "F850GS": [{ code: "K81", from: 2018, to: 2023 }],
          "S1000RR": [{ code: "K46", from: 2009, to: 2018 }, { code: "K67", from: 2019, to: 2026 }],
          "F900R": [{ code: "K83", from: 2020, to: 2026 }]
        },
        "KTM": {
          "640 LC4": [{ code: "1998–2006", from: 1998, to: 2006 }],
          "950 Adventure": [{ code: "2003–2006", from: 2003, to: 2006 }],
          "990 Super Duke": [{ code: "2005–2013", from: 2005, to: 2013 }],
          "390 Duke": [{ code: "2013–2016", from: 2013, to: 2016 }, { code: "2017–2023", from: 2017, to: 2023 }, { code: "2024+", from: 2024, to: 2026 }],
          "690 SMC R": [{ code: "2008–2011", from: 2008, to: 2011 }, { code: "2012–2018", from: 2012, to: 2018 }, { code: "2019+", from: 2019, to: 2026 }],
          "1290 Super Duke R": [{ code: "Gen 1", from: 2014, to: 2016 }, { code: "Gen 2", from: 2017, to: 2019 }, { code: "Gen 3", from: 2020, to: 2023 }]
        },
        "Ducati": {
          "Monster 600/750/900": [{ code: "Carb", from: 1993, to: 2001 }],
          "916/996/998": [{ code: "Desmoquattro", from: 1994, to: 2004 }],
          "Monster 821": [{ code: "2014–2017", from: 2014, to: 2017 }, { code: "2018+", from: 2018, to: 2021 }],
          "Monster 1200": [{ code: "2014–2016", from: 2014, to: 2016 }, { code: "2017+", from: 2017, to: 2021 }],
          "Panigale V4": [{ code: "2018–2021", from: 2018, to: 2021 }, { code: "2022+", from: 2022, to: 2026 }],
          "Multistrada 1200": [{ code: "2010–2014", from: 2010, to: 2014 }, { code: "2015–2017", from: 2015, to: 2017 }]
        },
        "Triumph": {
          "Speed Triple 955i": [{ code: "T509/595N", from: 1997, to: 2004 }],
          "Daytona 675": [{ code: "2006–2012", from: 2006, to: 2012 }, { code: "2013–2017", from: 2013, to: 2017 }],
          "Street Triple 675": [{ code: "2007–2012", from: 2007, to: 2012 }, { code: "2013–2016", from: 2013, to: 2016 }],
          "Street Triple 765": [{ code: "2017–2019", from: 2017, to: 2019 }, { code: "2020–2022", from: 2020, to: 2022 }, { code: "2023+", from: 2023, to: 2026 }],
          "Tiger 900": [{ code: "2020–2023", from: 2020, to: 2023 }, { code: "2024+", from: 2024, to: 2026 }]
        }
      },
      quad: {
        "Yamaha": {
          "Banshee 350": [{ code: "YFZ350", from: 1990, to: 2006 }],
          "Warrior 350": [{ code: "YFM350X", from: 1990, to: 2004 }],
          "Big Bear 350/400": [{ code: "YFM350/400", from: 1990, to: 2012 }],
          "YFM660R Raptor": [{ code: "Gen 1", from: 2001, to: 2005 }],
          "YFM700R Raptor": [{ code: "2006–2012", from: 2006, to: 2012 }, { code: "2013–2020", from: 2013, to: 2020 }, { code: "2021+", from: 2021, to: 2026 }],
          "YFM350R Raptor": [{ code: "2004–2013", from: 2004, to: 2013 }],
          "YFM450 Grizzly": [{ code: "2007–2014", from: 2007, to: 2014 }, { code: "2016+", from: 2016, to: 2025 }],
          "YFM700 Grizzly": [{ code: "2007–2013", from: 2007, to: 2013 }, { code: "2014–2015", from: 2014, to: 2015 }, { code: "2016+", from: 2016, to: 2026 }],
          "YFZ450": [{ code: "Carb", from: 2004, to: 2013 }],
          "YFZ450R": [{ code: "2009–2013", from: 2009, to: 2013 }, { code: "2014+", from: 2014, to: 2026 }],
          "Kodiak 700": [{ code: "2016+", from: 2016, to: 2026 }]
        },
        "Can-Am": {
          "Traxter / Quest": [{ code: "500/650", from: 1999, to: 2005 }],
          "Outlander 400/500/650/800": [{ code: "G1", from: 2003, to: 2012 }],
          "Outlander 570": [{ code: "G2L", from: 2016, to: 2023 }],
          "Outlander 650": [{ code: "G2", from: 2013, to: 2022 }, { code: "G2L", from: 2015, to: 2023 }, { code: "G3L", from: 2023, to: 2026 }],
          "Outlander 850": [{ code: "G2", from: 2016, to: 2023 }],
          "Outlander 1000R": [{ code: "G2", from: 2016, to: 2023 }, { code: "G3", from: 2023, to: 2026 }],
          "Renegade 850": [{ code: "G2", from: 2016, to: 2023 }],
          "Renegade 1000R": [{ code: "G2", from: 2016, to: 2023 }]
        },
        "Polaris": {
          "Sportsman 400/500": [{ code: "1996–2013", from: 1996, to: 2013 }],
          "Predator 500": [{ code: "2003–2007", from: 2003, to: 2007 }],
          "Sportsman 570": [{ code: "2014–2020", from: 2014, to: 2020 }, { code: "2021+", from: 2021, to: 2026 }],
          "Sportsman 850": [{ code: "XP", from: 2009, to: 2014 }, { code: "SP", from: 2015, to: 2026 }],
          "Sportsman 1000 XP": [{ code: "2015+", from: 2015, to: 2026 }],
          "Scrambler 850": [{ code: "2013+", from: 2013, to: 2026 }]
        },
        "Honda": {
          "TRX300EX": [{ code: "1993–2008", from: 1993, to: 2008 }],
          "TRX400EX": [{ code: "1999–2004", from: 1999, to: 2004 }, { code: "2005–2014", from: 2005, to: 2014 }],
          "TRX450R": [{ code: "2004–2005", from: 2004, to: 2005 }, { code: "2006–2014", from: 2006, to: 2014 }],
          "TRX420 Rancher": [{ code: "2007–2013", from: 2007, to: 2013 }, { code: "2014–2019", from: 2014, to: 2019 }, { code: "2020+", from: 2020, to: 2026 }],
          "TRX500 Foreman": [{ code: "2005–2011", from: 2005, to: 2011 }, { code: "2012–2019", from: 2012, to: 2019 }]
        },
        "Suzuki": {
          "QuadRunner 250/300": [{ code: "LT-4WD/F", from: 1990, to: 2002 }],
          "LT-Z400 QuadSport": [{ code: "K3/K4", from: 2003, to: 2004 }, { code: "K5–K8", from: 2005, to: 2008 }, { code: "L0+", from: 2009, to: 2014 }],
          "LT-A750X KingQuad": [{ code: "2008–2018", from: 2008, to: 2018 }, { code: "2019+", from: 2019, to: 2026 }],
          "LT-A500X KingQuad": [{ code: "2011+", from: 2011, to: 2026 }],
          "LT-R450 QuadRacer": [{ code: "2006–2009", from: 2006, to: 2009 }]
        },
        "Kawasaki": {
          "Bayou 300/400": [{ code: "1990–2004", from: 1990, to: 2004 }],
          "Prairie 360/400/650/700": [{ code: "1997–2013", from: 1997, to: 2013 }],
          "KFX450R": [{ code: "2008–2014", from: 2008, to: 2014 }],
          "KFX700": [{ code: "2004–2009", from: 2004, to: 2009 }],
          "Brute Force 750": [{ code: "2005–2011", from: 2005, to: 2011 }, { code: "2012–2021", from: 2012, to: 2021 }, { code: "2022+", from: 2022, to: 2026 }]
        },
        "CFMoto": {
          "CForce 450L": [{ code: "2016–2020", from: 2016, to: 2020 }, { code: "2021+", from: 2021, to: 2026 }],
          "CForce 520L": [{ code: "2018+", from: 2018, to: 2026 }],
          "CForce 625": [{ code: "2020+", from: 2020, to: 2026 }],
          "CForce 850 XC": [{ code: "2018+", from: 2018, to: 2026 }],
          "CForce 1000": [{ code: "2019+", from: 2019, to: 2026 }]
        },
        "Arctic Cat": {
          "Alterra 700": [{ code: "2016+", from: 2016, to: 2025 }],
          "MudPro 700": [{ code: "2009–2017", from: 2009, to: 2017 }],
          "DVX 400": [{ code: "2004–2008", from: 2004, to: 2008 }]
        }
      }
    };

    let vehicleType = "moto";
    let selectedGen = null;

    function setStatus(message) {
      document.getElementById("status-msg").textContent = message || "";
    }

    function clearResults() {
      const el = document.getElementById("results");
      el.innerHTML = "";
      el.style.display = "none";
    }

    function clearModelAndGen() {
      document.getElementById("model").value = "";
      selectedGen = null;
      renderGenHints();
      clearResults();
    }

    function setVehicleType(type) {
      vehicleType = type;
      document.getElementById("btn-moto").classList.toggle("active", type === "moto");
      document.getElementById("btn-quad").classList.toggle("active", type === "quad");

      document.getElementById("brand").value = "";
      document.getElementById("year").value = "";
      clearModelAndGen();

      renderBrandHints();
      renderYearHints();
      renderModelHints();
    }

    function findBrandMap(brandInput) {
      const map = CATALOG[vehicleType];
      const normalized = (brandInput || "").trim().toLowerCase();
      if (!normalized) return null;
      const exactKey = Object.keys(map).find(k => k.toLowerCase() === normalized);
      if (exactKey) return map[exactKey];
      const partialKey = Object.keys(map).find(k => k.toLowerCase().includes(normalized));
      return partialKey ? map[partialKey] : null;
    }

    function onBrandInput() {
      clearModelAndGen();
      renderYearHints();
      renderModelHints();
    }

    function onYearInput() {
      selectedGen = null;
      renderYearChipsHighlight();
      renderModelHints();
      renderGenHints();
      clearResults();
    }

    function onModelInput() {
      selectedGen = null;
      renderGenHints();
      clearResults();
    }

    function renderBrandHints() {
      const brands = Object.keys(CATALOG[vehicleType]);
      const datalist = document.getElementById("brand-list");
      const chips = document.getElementById("brand-chips");

      datalist.innerHTML = brands.map(b => `<option value="${b}">`).join("");
      chips.innerHTML = "";

      brands.forEach(brand => {
        const btn = document.createElement("button");
        btn.type = "button";
        btn.className = "chip";
        btn.textContent = brand;
        btn.onclick = () => {
          document.getElementById("brand").value = brand;
          onBrandInput();
          document.getElementById("year").focus();
        };
        chips.appendChild(btn);
      });
    }

    function renderYearHints() {
      const yearList = document.getElementById("year-list");
      const chips = document.getElementById("year-chips");
      const years = [];
      for (let y = MAX_YEAR; y >= MIN_YEAR; y--) years.push(y);

      yearList.innerHTML = years.map(y => `<option value="${y}">`).join("");
      chips.innerHTML = "";

      const quickYears = [2024, 2020, 2016, 2012, 2008, 2005, 2000, 1995];
      quickYears.forEach(y => {
        const btn = document.createElement("button");
        btn.type = "button";
        btn.className = "chip";
        btn.dataset.year = String(y);
        btn.textContent = String(y);
        btn.onclick = () => {
          document.getElementById("year").value = String(y);
          onYearInput();
          document.getElementById("model").focus();
        };
        chips.appendChild(btn);
      });
      renderYearChipsHighlight();
    }

    function renderYearChipsHighlight() {
      const val = document.getElementById("year").value.trim();
      document.querySelectorAll("#year-chips .chip").forEach(btn => {
        btn.classList.toggle("selected", btn.dataset.year === val);
      });
    }

    function getModelsForBrandAndYear(brandInput, yearVal) {
      const brandMap = findBrandMap(brandInput);
      if (!brandMap) return [];

      const entries = Object.entries(brandMap);
      if (Number.isNaN(yearVal)) {
        return entries.map(([model, gens]) => ({ model, gens }));
      }

      return entries
        .map(([model, gens]) => {
          const matchingGens = gens.filter(g => yearVal >= g.from && yearVal <= g.to);
          return { model, gens: matchingGens };
        })
        .filter(item => item.gens.length > 0);
    }

    function renderModelHints() {
      const brandVal = document.getElementById("brand").value.trim();
      const yearRaw = document.getElementById("year").value.trim();
      const yearVal = yearRaw ? parseInt(yearRaw, 10) : NaN;

      const datalist = document.getElementById("model-list");
      const chips = document.getElementById("model-chips");
      const note = document.getElementById("model-note");

      if (!brandVal) {
        datalist.innerHTML = "";
        chips.innerHTML = `<span class="empty">Najpierw wybierz markę</span>`;
        note.textContent = "Krok 1: marka → Krok 2: rocznik → Krok 3: model.";
        return;
      }

      const matched = getModelsForBrandAndYear(brandVal, yearVal);
      const names = matched.map(m => m.model);

      datalist.innerHTML = names.map(m => `<option value="${escapeHtml(m)}">`).join("");
      chips.innerHTML = "";

      if (!matched.length) {
        note.textContent = `Brak modeli w katalogu dla ${brandVal} (${yearVal || "wybrany rok"}) — możesz wpisać dowolny model ręcznie.`;
        chips.innerHTML = `<span class="empty">Wpisz model ręcznie (np. GSX-1000)</span>`;
        return;
      }

      note.textContent = Number.isNaN(yearVal)
        ? `Dostępne modele dla ${brandVal} (1990–2026): ${matched.length}. Wybierz rocznik, aby zawęzić.`
        : `Modele ${brandVal} pasujące do rocznika ${yearVal}: ${matched.length} (możesz też wpisać własny).`;

      matched.slice(0, 12).forEach(item => {
        const btn = document.createElement("button");
        btn.type = "button";
        btn.className = "chip";
        btn.textContent = item.model;
        btn.onclick = () => {
          document.getElementById("model").value = item.model;
          selectedGen = item.gens.length === 1 ? { ...item.gens[0] } : null;
          renderGenHints();
          clearResults();
        };
        chips.appendChild(btn);
      });
    }

    function findGenList(brandInput, modelInput, yearVal) {
      const brandMap = findBrandMap(brandInput);
      const modelNorm = (modelInput || "").trim().toLowerCase();
      if (!brandMap || !modelNorm) return [];

      const exactKey = Object.keys(brandMap).find(k => k.toLowerCase() === modelNorm);
      const partialKey = exactKey || Object.keys(brandMap).find(k =>
        k.toLowerCase().includes(modelNorm) || modelNorm.includes(k.toLowerCase())
      );
      if (!partialKey) return [];

      const gens = brandMap[partialKey];
      if (Number.isNaN(yearVal)) return gens;
      const filtered = gens.filter(g => yearVal >= g.from && yearVal <= g.to);
      return filtered.length ? filtered : gens;
    }

    function renderGenHints() {
      const brandVal = document.getElementById("brand").value.trim();
      const modelVal = document.getElementById("model").value.trim();
      const yearRaw = document.getElementById("year").value.trim();
      const yearVal = yearRaw ? parseInt(yearRaw, 10) : NaN;

      const gens = findGenList(brandVal, modelVal, yearVal);
      const container = document.getElementById("gen-chips");
      container.innerHTML = "";

      if (!gens.length) {
        container.innerHTML = `<span class="empty">Brak przypisanego kodu (zapytanie użyje modelu i rocznika)</span>`;
        return;
      }

      gens.forEach(gen => {
        const isSelected = selectedGen && selectedGen.code === gen.code && selectedGen.from === gen.from;
        const btn = document.createElement("button");
        btn.type = "button";
        btn.className = "chip" + (isSelected ? " selected" : "");
        btn.textContent = `${gen.code} (${gen.from}–${gen.to})`;
        btn.onclick = () => {
          selectedGen = isSelected ? null : { ...gen };
          renderGenHints();
          clearResults();
        };
        container.appendChild(btn);
      });
    }

    function buildModelQuery(model) {
      if (!model) return "";
      const variants = new Set([model.trim()]);
      const compact = model.replace(/[\s-]+/g, "").toUpperCase();
      variants.add(compact);

      const match = compact.match(/^([A-Z]{2,6}R?)(\d{2,4}[A-Z]*)$/);
      if (match) {
        variants.add(`${match[1]}-${match[2]}`);
        variants.add(`${match[1]} ${match[2]}`);
      }
      return `(${[...variants].map(v => `"${v}"`).join(" OR ")})`;
    }

    function buildGenQuery(gen) {
      if (!gen || !gen.code) return "";
      const parts = gen.code.split(/[\/–-]/).map(s => s.trim()).filter(Boolean);
      const unique = [...new Set([gen.code, ...parts])];
      return unique.length > 1 ? `(${unique.map(v => `"${v}"`).join(" OR ")})` : `"${gen.code}"`;
    }

    function sanitizeEntry(item, fallbackType) {
      if (!item || typeof item !== "object") return null;
      const type = item.type === "quad" || item.type === "moto" ? item.type : fallbackType;
      const brand = typeof item.brand === "string" ? item.brand.trim() : "";
      const model = typeof item.model === "string" ? item.model.trim() : "";
      const gen = typeof item.gen === "string" ? item.gen.trim() : "";
      const genFromNum = parseInt(item.genFrom, 10);
      const genToNum = parseInt(item.genTo, 10);
      const yearNum = item.year === "" || item.year === null || item.year === undefined ? "" : parseInt(item.year, 10);
      const year = Number.isInteger(yearNum) && yearNum >= MIN_YEAR && yearNum <= MAX_YEAR ? yearNum : "";
      if (!brand && !model) return null;
      return {
        type,
        brand,
        model,
        gen,
        genFrom: Number.isInteger(genFromNum) ? genFromNum : "",
        genTo: Number.isInteger(genToNum) ? genToNum : "",
        year
      };
    }

    function loadHistory() {
      try {
        const raw = localStorage.getItem(STORAGE_KEY);
        const parsed = raw ? JSON.parse(raw) : {};
        return {
          moto: (Array.isArray(parsed.moto) ? parsed.moto : []).map(i => sanitizeEntry(i, "moto")).filter(Boolean).slice(0, MAX_PER_CATEGORY),
          quad: (Array.isArray(parsed.quad) ? parsed.quad : []).map(i => sanitizeEntry(i, "quad")).filter(Boolean).slice(0, MAX_PER_CATEGORY)
        };
      } catch {
        return { moto: [], quad: [] };
      }
    }

    function mergeBucket(existing, incoming, type) {
      const combined = [...incoming, ...existing].map(item => sanitizeEntry(item, type)).filter(Boolean);
      const seen = new Set();
      const deduped = [];
      for (const item of combined) {
        const key = `${item.brand.toLowerCase()}|${item.model.toLowerCase()}|${(item.gen || "").toLowerCase()}|${item.year}`;
        if (!seen.has(key)) {
          seen.add(key);
          deduped.push(item);
        }
      }
      return deduped.slice(0, MAX_PER_CATEGORY);
    }

    function saveToHistory(entry) {
      const history = loadHistory();
      history[entry.type] = mergeBucket(history[entry.type], [entry], entry.type);
      localStorage.setItem(STORAGE_KEY, JSON.stringify(history));
      renderHistory();
    }

    function clearHistory() {
      localStorage.removeItem(STORAGE_KEY);
      renderHistory();
      setStatus("Historia została wyczyszczona.");
    }

    function exportHistoryJson() {
      const history = loadHistory();
      const payload = { app: "MotoManual Finder", version: 4, exportedAt: new Date().toISOString(), history };
      const blob = new Blob([JSON.stringify(payload, null, 2)], { type: "application/json" });
      const url = URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = url;
      a.download = `motomanual-history-${new Date().toISOString().slice(0, 10)}.json`;
      document.body.appendChild(a);
      a.click();
      a.remove();
      setTimeout(() => URL.revokeObjectURL(url), 1000);
      setStatus("Wyeksportowano historię do pliku JSON.");
    }

    function triggerImportJson() {
      const input = document.getElementById("import-file");
      input.value = "";
      input.click();
    }

    function handleImportJson(event) {
      const file = event.target.files && event.target.files[0];
      if (!file) return;
      const reader = new FileReader();
      reader.onload = () => {
        try {
          const parsed = JSON.parse(String(reader.result || ""));
          const source = parsed && parsed.history && typeof parsed.history === "object" ? parsed.history : parsed;
          const incomingMoto = Array.isArray(source.moto) ? source.moto : [];
          const incomingQuad = Array.isArray(source.quad) ? source.quad : [];
          const current = loadHistory();
          const merged = {
            moto: mergeBucket(current.moto, incomingMoto, "moto"),
            quad: mergeBucket(current.quad, incomingQuad, "quad")
          };
          localStorage.setItem(STORAGE_KEY, JSON.stringify(merged));
          renderHistory();
          const count =
            incomingMoto.map(i => sanitizeEntry(i, "moto")).filter(Boolean).length +
            incomingQuad.map(i => sanitizeEntry(i, "quad")).filter(Boolean).length;
          setStatus(`Zaimportowano ${count} wpisów do historii.`);
        } catch {
          setStatus("Nie udało się odczytać pliku JSON.");
        }
      };
      reader.readAsText(file);
    }

    function renderHistory() {
      const history = loadHistory();
      renderHistoryBucket("history-moto", history.moto, "moto");
      renderHistoryBucket("history-quad", history.quad, "quad");
    }

    function renderHistoryBucket(containerId, items, type) {
      const el = document.getElementById(containerId);
      el.innerHTML = "";
      if (!items.length) {
        el.innerHTML = `<div class="empty">Brak zapisanych wpisów</div>`;
        return;
      }
      items.forEach(item => {
        const btn = document.createElement("button");
        btn.type = "button";
        btn.className = "history-item";
        const title = [item.brand, item.model].filter(Boolean).join(" ") || "Bez nazwy";
        const meta = [item.gen ? `Kod: ${item.gen}` : null, item.year ? `Rocznik ${item.year}` : "Dowolny rocznik"].filter(Boolean).join(" · ");
        btn.innerHTML = `${escapeHtml(title)}<small>${escapeHtml(meta)}</small>`;
        btn.onclick = () => {
          vehicleType = type;
          document.getElementById("btn-moto").classList.toggle("active", type === "moto");
          document.getElementById("btn-quad").classList.toggle("active", type === "quad");
          document.getElementById("brand").value = item.brand || "";
          document.getElementById("year").value = item.year || "";
          renderBrandHints();
          renderYearHints();
          renderModelHints();
          document.getElementById("model").value = item.model || "";
          selectedGen = (item.gen && item.genFrom && item.genTo)
            ? { code: item.gen, from: item.genFrom, to: item.genTo }
            : null;
          renderGenHints();
          generateLinks(false);
        };
        el.appendChild(btn);
      });
    }

    function escapeHtml(str) {
      return String(str).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
    }

    function googleUrl(query) {
      return "https://www.google.com/search?q=" + encodeURIComponent(query);
    }

    function generateLinks(shouldSave = true) {
      const brand = document.getElementById("brand").value.trim();
      const yearRaw = document.getElementById("year").value.trim();
      const yearVal = yearRaw ? parseInt(yearRaw, 10) : NaN;
      const model = document.getElementById("model").value.trim();

      if (!brand && !model) {
        alert("Wybierz markę oraz wpisz lub wybierz model.");
        return;
      }

      const typeHint = vehicleType === "quad" ? "(ATV OR quad)" : "motorcycle";
      const brandPart = brand ? `"${brand}"` : "";
      const modelPart = buildModelQuery(model);
      const genPart = buildGenQuery(selectedGen);
      const base = [brandPart, modelPart, genPart].filter(Boolean).join(" ");
      const manualTerms = `("service manual" OR "workshop manual" OR "repair manual")`;
      const resultsEl = document.getElementById("results");
      resultsEl.innerHTML = "";
      const links = [];

      if (!Number.isNaN(yearVal)) {
        links.push({
          title: `1. Dokładny rocznik (${yearVal}) – PDF`,
          desc: "Szuka PDF dla marki, wariantów modelu i wybranego roku.",
          url: googleUrl(`${base} "${yearVal}" ${manualTerms} filetype:pdf`)
        });
        const yFrom = selectedGen ? Math.max(selectedGen.from, yearVal - 2) : Math.max(MIN_YEAR, yearVal - 2);
        const yTo = selectedGen ? Math.min(selectedGen.to, yearVal + 2) : Math.min(MAX_YEAR, yearVal + 2);
        links.push({
          title: `2. Zbliżone roczniki (${yFrom}–${yTo}) – PDF`,
          desc: selectedGen ? `W granicach generacji ${selectedGen.code}.` : "Zakres sąsiednich roczników.",
          url: googleUrl(`${base} ${yFrom}..${yTo} ${manualTerms} filetype:pdf`)
        });
      }

      links.push({
        title: "3. Dowolny rocznik dla modelu – PDF",
        desc: "Pomija rok, jeśli konkretny rocznik nie ma osobnego PDF.",
        url: googleUrl(`${base} ${typeHint} ${manualTerms} filetype:pdf`)
      });

      links.push({
        title: "4. Bazy i fora (ManualsLib, Archive.org, Reddit)",
        desc: "Szersze przeszukanie darmowych źródeł.",
        url: googleUrl(`${base} ${Number.isNaN(yearVal) ? "" : yearVal} ${manualTerms} (site:manualslib.com OR site:archive.org OR site:manualzz.com OR site:reddit.com)`)
      });

      links.forEach(item => {
        const a = document.createElement("a");
        a.className = "card";
        a.href = item.url;
        a.target = "_blank";
        a.rel = "noopener noreferrer";
        a.innerHTML = `<strong>${escapeHtml(item.title)}</strong><span>${escapeHtml(item.desc)}</span>`;
        resultsEl.appendChild(a);
      });

      resultsEl.style.display = "flex";

      if (shouldSave) {
        saveToHistory({
          type: vehicleType,
          brand,
          model,
          gen: selectedGen ? selectedGen.code : "",
          genFrom: selectedGen ? selectedGen.from : "",
          genTo: selectedGen ? selectedGen.to : "",
          year: Number.isNaN(yearVal) ? "" : yearVal
        });
        setStatus("");
      }
    }

    if ("serviceWorker" in navigator) {
      window.addEventListener("load", () => {
        navigator.serviceWorker.register("./service-worker.js").catch(() => {});
      });
    }

    renderBrandHints();
    renderYearHints();
    renderModelHints();
    renderHistory();
  </script>
</body>
</html>
