import './style.css';

const stats = [
  ['Total pembelian', 'Rp 284,6 jt', 'Bulan berjalan', 'up'],
  ['Transaksi pembelian', '24', '6 menunggu penerimaan', 'neutral'],
  ['PO aktif', '18', '4 diterima sebagian', 'neutral'],
  ['Invoice belum lunas', 'Rp 96,2 jt', '9 invoice', 'warning'],
];

const orders = [
  ['PO-2026-00124', 'PT Sumber Kertas', '12 Des 2026', 'Rp 18.750.000', 'Diterima sebagian', 'partial'],
  ['PO-2026-00123', 'CV Berkah Pangan', '11 Des 2026', 'Rp 42.300.000', 'Menunggu barang', 'waiting'],
  ['PO-2026-00122', 'PT Sinar Bersih', '09 Des 2026', 'Rp 9.850.000', 'Selesai', 'done'],
  ['PO-2026-00121', 'PT Kemasindo Jaya', '08 Des 2026', 'Rp 31.200.000', 'Selesai', 'done'],
];

document.querySelector('#app').innerHTML = `
  <div class="shell">
    <aside class="sidebar">
      <div class="brand"><span class="brand-mark">I</span><span>INTIBOGA<span class="muted">LOGISTIC</span></span></div>
      <div class="workspace"><span class="avatar">AL</span><span><b>Admin Logistik</b><small>Head Office</small></span><span class="chevron">⌄</span></div>
      <nav>
        <div class="nav-label">MENU UTAMA</div>
        <a class="active">▦ <span>Dashboard</span></a><a>◫ <span>Permintaan Kebutuhan</span><em>12</em></a><a>▤ <span>Purchase Order</span></a><a>◧ <span>Penerimaan Barang</span><em class="orange">4</em></a><a>▱ <span>Invoice</span></a><a>◉ <span>Persediaan</span></a>
        <div class="nav-label space">LAINNYA</div>
        <a>⌘ <span>Supplier</span></a><a>▥ <span>Laporan</span></a><a>⚙ <span>Pengaturan</span></a>
      </nav>
      <div class="help"><b>Butuh bantuan?</b><p>Hubungi tim support kami untuk bantuan.</p><button>Hubungi Support →</button></div>
    </aside>
    <main class="main">
      <header><div><p class="eyebrow">SENIN, 14 DESEMBER 2026</p><h1>Selamat pagi, Admin Logistik <span>✦</span></h1><p class="sub">Berikut ringkasan aktivitas procurement Anda hari ini.</p></div><div class="header-actions"><button class="icon">⌕</button><button class="icon">♧<i></i></button><button class="primary">＋ Buat Purchase Order</button></div></header>
      <section class="cards">${stats.map(([a,b,c,t])=>`<article class="stat"><p>${a}</p><strong>${b}</strong><small class="${t}">${t==='up'?'↗ ':t==='warning'?'● ':''}${c}</small></article>`).join('')}</section>
      <section class="content-grid"><div class="panel large"><div class="panel-head"><div><h2>Aktivitas pembelian</h2><p>Ringkasan nilai pembelian 6 bulan terakhir</p></div><select><option>6 bulan terakhir</option></select></div><div class="chart"><div class="ylabels"><span>Rp 100 jt</span><span>Rp 75 jt</span><span>Rp 50 jt</span><span>Rp 25 jt</span><span>Rp 0</span></div><div class="bars">${[38,55,44,72,61,91].map((h,i)=>`<div class="bar-wrap"><div class="bar" style="height:${h}%"><span>Rp ${[38,55,44,72,61,91][i]} jt</span></div><small>${['Jul','Agt','Sep','Okt','Nov','Des'][i]}</small></div>`).join('')}</div></div></div>
      <div class="panel"><div class="panel-head"><div><h2>Status pengadaan</h2><p>Distribusi status PO aktif</p></div></div><div class="donut"><div class="donut-inner"><b>18</b><small>Total PO</small></div></div><div class="legend"><span><i class="dot green"></i>Selesai <b>10</b></span><span><i class="dot blue"></i>Diterima sebagian <b>4</b></span><span><i class="dot yellow"></i>Menunggu barang <b>4</b></span></div></div></section>
      <section class="panel table-panel"><div class="panel-head"><div><h2>Purchase Order terbaru</h2><p>Daftar transaksi pembelian terbaru</p></div><button class="link">Lihat semua →</button></div><table><thead><tr><th>NOMOR PO</th><th>SUPPLIER</th><th>TANGGAL</th><th>TOTAL</th><th>STATUS</th><th></th></tr></thead><tbody>${orders.map(o=>`<tr><td><b>${o[0]}</b></td><td>${o[1]}</td><td>${o[2]}</td><td><b>${o[3]}</b></td><td><span class="pill ${o[5]}">${o[4]}</span></td><td>•••</td></tr>`).join('')}</tbody></table></section>
    </main>
  </div>`;
