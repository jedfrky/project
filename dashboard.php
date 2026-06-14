<?php
$host = "localhost";
$user = "root";
$pass = "";
$db   = "classicmodels_dw";

$conn = new mysqli($host, $user, $pass, $db);
if ($conn->connect_error) {
    die("<p style='color:red'>Connection failed: " . $conn->connect_error . "</p>");
}

// ============================================================
// READ FILTERS FROM URL (GET parameters)
// ============================================================
$start_date = $_GET['start_date'] ?? '2024-01-01';
$end_date   = $_GET['end_date']   ?? '2024-12-31';
$period     = $_GET['period']     ?? 'monthly';   // monthly, quarterly, semiannual, annual
$location   = $_GET['location']   ?? 'all';       // 'all' or a country name

// Sanitize dates for SQL
$start_date = $conn->real_escape_string($start_date);
$end_date   = $conn->real_escape_string($end_date);

// Build location filter clause (filters by customer country)
$loc_clause = "";
if ($location !== 'all') {
    $loc_safe = $conn->real_escape_string($location);
    $loc_clause = " AND dc.country = '$loc_safe' ";
}

// ============================================================
// GET LIST OF LOCATIONS FOR THE DROPDOWN
// ============================================================
$loc_result = $conn->query("SELECT DISTINCT country FROM dim_customer ORDER BY country ASC");
$locations = [];
while ($r = $loc_result->fetch_assoc()) {
    $locations[] = $r['country'];
}

// ============================================================
// QUERY 1: Best city markets
// ============================================================
$q1 = $conn->query("
    SELECT dc.city, dc.country,
           SUM(fs.totalSales) AS total_sales
    FROM fact_sales fs
    INNER JOIN dim_customer dc ON fs.customerKey = dc.customerKey
    INNER JOIN dim_date dd ON fs.dateKey = dd.dateKey
    WHERE dd.fullDate BETWEEN '$start_date' AND '$end_date'
    $loc_clause
    GROUP BY dc.city, dc.country
    ORDER BY total_sales DESC LIMIT 8
");
$cities = []; $city_sales = [];
while ($r = $q1->fetch_assoc()) {
    $cities[]     = $r['city'] . ', ' . $r['country'];
    $city_sales[] = round($r['total_sales'], 2);
}

// ============================================================
// QUERY 2: Best products
// ============================================================
$q2 = $conn->query("
    SELECT dp.productName,
           SUM(fs.totalSales) AS total_sales
    FROM fact_sales fs
    INNER JOIN dim_product dp ON fs.productKey = dp.productKey
    INNER JOIN dim_customer dc ON fs.customerKey = dc.customerKey
    INNER JOIN dim_date dd ON fs.dateKey = dd.dateKey
    WHERE dd.fullDate BETWEEN '$start_date' AND '$end_date'
    $loc_clause
    GROUP BY dp.productName
    ORDER BY total_sales DESC
");
$products = []; $prod_sales = [];
while ($r = $q2->fetch_assoc()) {
    $short = strlen($r['productName']) > 24 ? substr($r['productName'], 0, 24) . '…' : $r['productName'];
    $products[]   = $short;
    $prod_sales[] = round($r['total_sales'], 2);
}

// ============================================================
// QUERY 3: Best offices
// (location filter does NOT apply here — offices are independent of customer country)
// ============================================================
$q3 = $conn->query("
    SELECT dof.city AS office_city,
           SUM(fs.totalSales) AS total_sales
    FROM fact_sales fs
    INNER JOIN dim_office dof ON fs.officeKey = dof.officeKey
    INNER JOIN dim_date dd ON fs.dateKey = dd.dateKey
    WHERE dd.fullDate BETWEEN '$start_date' AND '$end_date'
    GROUP BY dof.city
    ORDER BY total_sales DESC
");
$offices = []; $off_sales = [];
while ($r = $q3->fetch_assoc()) {
    $offices[]   = $r['office_city'];
    $off_sales[] = round($r['total_sales'], 2);
}

// ============================================================
// QUERY 4: Best sales reps (Extra Question 1)
// ============================================================
$q4 = $conn->query("
    SELECT de.firstName, de.lastName,
           SUM(fs.totalSales) AS total_sales
    FROM fact_sales fs
    INNER JOIN dim_employee de ON fs.employeeKey = de.employeeKey
    INNER JOIN dim_customer dc ON fs.customerKey = dc.customerKey
    INNER JOIN dim_date dd ON fs.dateKey = dd.dateKey
    WHERE dd.fullDate BETWEEN '$start_date' AND '$end_date'
    $loc_clause
    GROUP BY de.employeeNumber, de.firstName, de.lastName
    ORDER BY total_sales DESC LIMIT 8
");
$reps = []; $rep_sales = [];
while ($r = $q4->fetch_assoc()) {
    $reps[]      = $r['firstName'] . ' ' . $r['lastName'];
    $rep_sales[] = round($r['total_sales'], 2);
}

// ============================================================
// QUERY 5: Sales by period (Extra Question 2)
// Period grouping depends on $period: monthly / quarterly / semiannual / annual
// ============================================================
switch ($period) {
    case 'quarterly':
        $group_expr = "CONCAT('Q', dd.quarter, ' ', dd.year)";
        $order_expr = "dd.year, dd.quarter";
        break;
    case 'semiannual':
        $group_expr = "CONCAT('H', IF(dd.monthNum <= 6, 1, 2), ' ', dd.year)";
        $order_expr = "dd.year, IF(dd.monthNum <= 6, 1, 2)";
        break;
    case 'annual':
        $group_expr = "CAST(dd.year AS CHAR)";
        $order_expr = "dd.year";
        break;
    default: // monthly
        $group_expr = "CONCAT(LEFT(dd.monthName,3), ' ', dd.year)";
        $order_expr = "dd.year, dd.monthNum";
        break;
}

$q5 = $conn->query("
    SELECT $group_expr AS period_label,
           SUM(fs.totalSales) AS total_sales
    FROM fact_sales fs
    INNER JOIN dim_date dd ON fs.dateKey = dd.dateKey
    INNER JOIN dim_customer dc ON fs.customerKey = dc.customerKey
    WHERE dd.fullDate BETWEEN '$start_date' AND '$end_date'
    $loc_clause
    GROUP BY period_label, $order_expr
    ORDER BY $order_expr
");
$periods = []; $period_sales = [];
while ($r = $q5->fetch_assoc()) {
    $periods[]      = $r['period_label'];
    $period_sales[] = round($r['total_sales'], 2);
}

// ============================================================
// SUMMARY TOTALS (respects all filters)
// ============================================================
$tot = $conn->query("
    SELECT SUM(fs.totalSales) AS grand_total,
           COUNT(DISTINCT fs.orderNumber) AS total_orders,
           SUM(fs.quantityOrdered) AS total_qty
    FROM fact_sales fs
    INNER JOIN dim_customer dc ON fs.customerKey = dc.customerKey
    INNER JOIN dim_date dd ON fs.dateKey = dd.dateKey
    WHERE dd.fullDate BETWEEN '$start_date' AND '$end_date'
    $loc_clause
")->fetch_assoc();

$grand_total  = $tot['grand_total']  ?? 0;
$total_orders = $tot['total_orders'] ?? 0;
$total_qty    = $tot['total_qty']    ?? 0;

$conn->close();
function js($arr) { return json_encode(array_values($arr)); }
?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Sales Dashboard</title>
<link href="https://fonts.googleapis.com/css2?family=Lexend+Deca:wght@300;400;500;600&display=swap" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
<style>
  *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

  :root {
    --black:     #1c1c1e;
    --white:     #fafaf9;
    --lavender:  #c5bce8;
    --lav-light: #ede9f8;
    --lav-mid:   #a89fd4;
    --red:       #d4605a;
    --red-light: #f5e5e4;
    --border:    #e4e0f0;
    --muted:     #7a7690;
  }

  body {
    font-family: 'Lexend Deca', sans-serif;
    background: var(--white);
    color: var(--black);
  }

  header {
    background: var(--black);
    padding: 2rem 2.5rem;
    display: flex;
    align-items: center;
    justify-content: space-between;
    flex-wrap: wrap;
    gap: 0.5rem;
  }
  header h1 { font-size: 1.3rem; font-weight: 500; color: var(--white); letter-spacing: -0.3px; }
  header .sub { font-size: 0.72rem; color: var(--lavender); font-weight: 300; letter-spacing: 0.08em; text-transform: uppercase; }

  /* Filter bar */
  .filters {
    background: #fff;
    border-bottom: 1px solid var(--border);
    padding: 1.25rem 2.5rem;
    display: flex;
    flex-wrap: wrap;
    gap: 1.25rem;
    align-items: flex-end;
  }
  .filter-group { display: flex; flex-direction: column; gap: 0.35rem; }
  .filter-group label {
    font-size: 0.65rem;
    text-transform: uppercase;
    letter-spacing: 0.12em;
    color: var(--muted);
    font-weight: 400;
  }
  .filter-group input,
  .filter-group select {
    font-family: 'Lexend Deca', sans-serif;
    font-size: 0.85rem;
    padding: 0.5rem 0.75rem;
    border: 1.5px solid var(--border);
    border-radius: 6px;
    background: var(--white);
    color: var(--black);
    min-width: 150px;
  }
  .filter-group input:focus,
  .filter-group select:focus {
    outline: none;
    border-color: var(--lavender);
  }
  .filter-btn {
    font-family: 'Lexend Deca', sans-serif;
    font-size: 0.85rem;
    font-weight: 500;
    padding: 0.55rem 1.5rem;
    border: none;
    border-radius: 6px;
    background: var(--lavender);
    color: var(--black);
    cursor: pointer;
    transition: background 0.15s;
  }
  .filter-btn:hover { background: var(--lav-mid); }
  .filter-reset {
    font-family: 'Lexend Deca', sans-serif;
    font-size: 0.78rem;
    color: var(--muted);
    text-decoration: none;
    border: 1.5px solid var(--border);
    border-radius: 6px;
    padding: 0.5rem 1rem;
    background: var(--white);
  }
  .filter-reset:hover { border-color: var(--red); color: var(--red); }

  /* Summary strip */
  .summary {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    border-bottom: 1px solid var(--border);
  }
  .summary-card {
    padding: 1.6rem 2.5rem;
    border-right: 1px solid var(--border);
    background: #fff;
  }
  .summary-card:last-child { border-right: none; }
  .summary-card .label {
    font-size: 0.68rem;
    text-transform: uppercase;
    letter-spacing: 0.12em;
    color: var(--muted);
    font-weight: 400;
    margin-bottom: 0.5rem;
  }
  .summary-card .value {
    font-size: 1.9rem;
    font-weight: 300;
    color: var(--black);
    letter-spacing: -1px;
  }
  .summary-card .value span {
    font-size: 1rem;
    color: var(--muted);
    font-weight: 300;
  }

  /* Charts grid */
  .grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 1px;
    background: var(--border);
    margin: 1px;
  }
  .chart-box {
    background: #fff;
    padding: 1.75rem 2rem 1.5rem;
  }
  .chart-box.full { grid-column: 1 / -1; }

  .chart-label {
    display: inline-block;
    font-size: 0.62rem;
    font-weight: 500;
    text-transform: uppercase;
    letter-spacing: 0.12em;
    color: var(--lav-mid);
    background: var(--lav-light);
    padding: 3px 9px;
    border-radius: 20px;
    margin-bottom: 0.5rem;
  }
  .chart-box h2 {
    font-size: 0.95rem;
    font-weight: 400;
    color: var(--black);
    margin-bottom: 1.25rem;
    line-height: 1.4;
  }

  .no-data {
    font-size: 0.85rem;
    color: var(--muted);
    font-weight: 300;
    padding: 2rem 0;
    text-align: center;
  }

  canvas { width: 100% !important; max-height: 260px; }
  .chart-box.full canvas { max-height: 240px; }

  footer {
    text-align: center;
    padding: 1.5rem;
    font-size: 0.7rem;
    color: var(--muted);
    font-weight: 300;
    letter-spacing: 0.05em;
    border-top: 1px solid var(--border);
    margin-top: 1px;
  }
</style>
</head>
<body>

<header>
  <h1>Sales Dashboard</h1>
  <span class="sub"><?= date('F j, Y') ?></span>
</header>

<!-- FILTER BAR -->
<form class="filters" method="GET" action="">

  <div class="filter-group">
    <label for="start_date">Start Date</label>
    <input type="date" id="start_date" name="start_date" value="<?= htmlspecialchars($start_date) ?>">
  </div>

  <div class="filter-group">
    <label for="end_date">End Date</label>
    <input type="date" id="end_date" name="end_date" value="<?= htmlspecialchars($end_date) ?>">
  </div>

  <div class="filter-group">
    <label for="period">View Period As</label>
    <select id="period" name="period">
      <option value="monthly"    <?= $period === 'monthly'    ? 'selected' : '' ?>>Monthly</option>
      <option value="quarterly"  <?= $period === 'quarterly'  ? 'selected' : '' ?>>Quarterly</option>
      <option value="semiannual" <?= $period === 'semiannual' ? 'selected' : '' ?>>Semi-Annually</option>
      <option value="annual"     <?= $period === 'annual'     ? 'selected' : '' ?>>Annually</option>
    </select>
  </div>

  <div class="filter-group">
    <label for="location">Location</label>
    <select id="location" name="location">
      <option value="all" <?= $location === 'all' ? 'selected' : '' ?>>All Locations</option>
      <?php foreach ($locations as $loc): ?>
      <option value="<?= htmlspecialchars($loc) ?>" <?= $location === $loc ? 'selected' : '' ?>>
        <?= htmlspecialchars($loc) ?>
      </option>
      <?php endforeach; ?>
    </select>
  </div>

  <button type="submit" class="filter-btn">Apply Filters</button>
  <a href="dashboard.php" class="filter-reset">Reset</a>

</form>

<!-- SUMMARY CARDS -->
<div class="summary">
  <div class="summary-card">
    <div class="label">Total Revenue</div>
    <div class="value"><span>$</span><?= number_format($grand_total, 0) ?></div>
  </div>
  <div class="summary-card">
    <div class="label">Total Orders</div>
    <div class="value"><?= number_format($total_orders) ?></div>
  </div>
  <div class="summary-card">
    <div class="label">Units Sold</div>
    <div class="value"><?= number_format($total_qty) ?></div>
  </div>
</div>

<!-- CHARTS GRID -->
<div class="grid">

  <div class="chart-box">
    <span class="chart-label">Question A</span>
    <h2>Which city is the best market for sales?</h2>
    <?php if (count($cities) > 0): ?>
      <canvas id="chart1"></canvas>
    <?php else: ?>
      <div class="no-data">No data for the selected filters.</div>
    <?php endif; ?>
  </div>

  <div class="chart-box">
    <span class="chart-label">Question B</span>
    <h2>Which product has the highest sales?</h2>
    <?php if (count($products) > 0): ?>
      <canvas id="chart2"></canvas>
    <?php else: ?>
      <div class="no-data">No data for the selected filters.</div>
    <?php endif; ?>
  </div>

  <div class="chart-box">
    <span class="chart-label">Question C</span>
    <h2>Which office provides the best sales support?</h2>
    <?php if (count($offices) > 0): ?>
      <canvas id="chart3"></canvas>
    <?php else: ?>
      <div class="no-data">No data for the selected filters.</div>
    <?php endif; ?>
  </div>

  <div class="chart-box">
    <span class="chart-label">Question D — Extra</span>
    <h2>Which sales rep closes the most orders?</h2>
    <?php if (count($reps) > 0): ?>
      <canvas id="chart4"></canvas>
    <?php else: ?>
      <div class="no-data">No data for the selected filters.</div>
    <?php endif; ?>
  </div>

  <div class="chart-box full">
    <span class="chart-label">Question E — Extra</span>
    <h2>Which <?= htmlspecialchars($period) ?> period has the most sales?</h2>
    <?php if (count($periods) > 0): ?>
      <canvas id="chart5"></canvas>
    <?php else: ?>
      <div class="no-data">No data for the selected filters.</div>
    <?php endif; ?>
  </div>

</div>

<footer><?= date('Y') ?></footer>

<script>
Chart.defaults.font.family = "'Lexend Deca', sans-serif";
Chart.defaults.font.size   = 11;
Chart.defaults.color       = '#7a7690';

const LAV       = '#c5bce8';
const LAV_LIGHT = '#ede9f8';
const LAV_MID   = '#a89fd4';
const LAV_DARK  = '#7a6fbb';
const RED       = '#d4605a';
const RED_LIGHT = '#f5e5e4';
const BLACK     = '#1c1c1e';
const BORDER    = '#e4e0f0';

function palette(n) {
  const cols = [LAV, RED, LAV_MID, '#e8a09d', LAV_DARK, '#f0c4c2', '#9b91cc', '#e88c87'];
  return Array.from({length: n}, (_, i) => cols[i % cols.length]);
}

function hBar() {
  return {
    indexAxis: 'y',
    responsive: true,
    plugins: {
      legend: { display: false },
      tooltip: {
        backgroundColor: BLACK,
        titleColor: '#fff',
        bodyColor: LAV_LIGHT,
        padding: 10,
        callbacks: { label: ctx => '  $' + ctx.parsed.x.toLocaleString() }
      }
    },
    scales: {
      x: {
        grid: { color: '#f0edf8', lineWidth: 1 },
        border: { display: false },
        ticks: { color: '#7a7690', callback: v => '$' + (v >= 1000 ? (v/1000).toFixed(0) + 'k' : v) }
      },
      y: {
        grid: { display: false },
        border: { display: false },
        ticks: { color: BLACK, font: { weight: '400' } }
      }
    }
  };
}

function vBar() {
  return {
    responsive: true,
    plugins: {
      legend: { display: false },
      tooltip: {
        backgroundColor: BLACK,
        titleColor: '#fff',
        bodyColor: LAV_LIGHT,
        padding: 10,
        callbacks: { label: ctx => '  $' + ctx.parsed.y.toLocaleString() }
      }
    },
    scales: {
      x: { grid: { display: false }, border: { display: false }, ticks: { color: BLACK } },
      y: {
        grid: { color: '#f0edf8', lineWidth: 1 },
        border: { display: false },
        ticks: { color: '#7a7690', callback: v => '$' + (v >= 1000 ? (v/1000).toFixed(0) + 'k' : v) }
      }
    }
  };
}

<?php if (count($cities) > 0): ?>
new Chart(document.getElementById('chart1'), {
  type: 'bar',
  data: {
    labels: <?= js($cities) ?>,
    datasets: [{ data: <?= js($city_sales) ?>, backgroundColor: palette(<?= count($cities) ?>), borderRadius: 4, borderSkipped: false }]
  },
  options: hBar()
});
<?php endif; ?>

<?php if (count($products) > 0): ?>
new Chart(document.getElementById('chart2'), {
  type: 'bar',
  data: {
    labels: <?= js($products) ?>,
    datasets: [{ data: <?= js($prod_sales) ?>, backgroundColor: palette(<?= count($products) ?>), borderRadius: 4, borderSkipped: false }]
  },
  options: hBar()
});
<?php endif; ?>

<?php if (count($offices) > 0): ?>
new Chart(document.getElementById('chart3'), {
  type: 'bar',
  data: {
    labels: <?= js($offices) ?>,
    datasets: [{ data: <?= js($off_sales) ?>, backgroundColor: palette(<?= count($offices) ?>), borderRadius: 4, borderSkipped: false }]
  },
  options: vBar()
});
<?php endif; ?>

<?php if (count($reps) > 0): ?>
new Chart(document.getElementById('chart4'), {
  type: 'bar',
  data: {
    labels: <?= js($reps) ?>,
    datasets: [{ data: <?= js($rep_sales) ?>, backgroundColor: palette(<?= count($reps) ?>), borderRadius: 4, borderSkipped: false }]
  },
  options: hBar()
});
<?php endif; ?>

<?php if (count($periods) > 0): ?>
new Chart(document.getElementById('chart5'), {
  type: 'bar',
  data: {
    labels: <?= js($periods) ?>,
    datasets: [{
      data: <?= js($period_sales) ?>,
      backgroundColor: <?= js($periods) ?>.map((_, i) => i % 2 === 0 ? LAV : RED_LIGHT),
      borderColor:     <?= js($periods) ?>.map((_, i) => i % 2 === 0 ? LAV_MID : RED),
      borderWidth: 1.5,
      borderRadius: 4,
      borderSkipped: false
    }]
  },
  options: vBar()
});
<?php endif; ?>
</script>
</body>
</html>