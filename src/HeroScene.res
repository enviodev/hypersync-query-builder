// The hero backdrop, in the style of envio.dev's product heroes (the dot grid,
// the brand gradient, the way it keeps clear of the copy) with a story of its
// own: queries being built. See drawBuilder below.
//
// The setup and run loop follow drawHeroGrid in enviodev/ui
// (src/components/views/marketing-site/MarketingPage.res). It runs only while
// on screen and the tab is visible, and stays still for reduced motion.
let draw: Dom.element => unit => unit = %raw(`
  function (canvas) {
    var motion = window.matchMedia("(prefers-reduced-motion: reduce)");
    var dots = document.createElement("canvas");
    var ctx = canvas.getContext("2d");
    var dpr = Math.min(window.devicePixelRatio || 1, 2);
    var cell = 22, clearance = 24, feather = 90;
    var W = 0, H = 0, cols = 0, rows = 0, ox = 0, oy = 0;
    var reach = [], copy = [], top = 0, bottom = 0, title = null;
    var raf = 0, last = performance.now();
    var stops = [[200, 145, 58], [216, 162, 74], [180, 138, 214], [138, 106, 208]];
    function rand(a, b) { return a + Math.random() * (b - a); }
    function shade() {
      var t = Math.random() * (stops.length - 1), k = Math.floor(t), f = t - k;
      var a = stops[k], b = stops[Math.min(k + 1, stops.length - 1)];
      return [0, 1, 2].map(function (n) { return Math.round(a[n] + (b[n] - a[n]) * f); });
    }
    function smooth(t) { t = Math.max(0, Math.min(1, t)); return t * t * (3 - 2 * t); }
    function setup() {
      canvas.style.height = "";
      var r = canvas.getBoundingClientRect();
      W = r.width; H = r.height;
      canvas.style.height = H + "px";
      canvas.width = W * dpr; canvas.height = H * dpr;
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      var section = canvas.closest("section");
      var h1 = section && section.querySelector("h1");
      var hb = h1 && h1.getBoundingClientRect();
      top = hb ? hb.top - r.top : H * 0.3;
      title = hb
        ? { x0: hb.left - r.left, x1: hb.right - r.left, y: hb.top - r.top + hb.height / 2 }
        : { x0: W / 2 - 150, x1: W / 2 + 150, y: top + 40 };
      bottom = H - 24;
      copy = section
        ? Array.from(section.querySelectorAll("nav, h1, p, a, button")).map(function (el) {
            var b = el.getBoundingClientRect();
            return { x0: b.left - r.left, y0: b.top - r.top, x1: b.right - r.left, y1: b.bottom - r.top,
              pad: el.matches("a, button") ? clearance * 2.6 : clearance };
          }).filter(function (b) { return b.x1 - b.x0 > 0 && b.y0 < H && b.y1 > 0; })
        : [];
      cols = Math.ceil(W / cell) + 1; rows = Math.ceil(H / cell) + 1;
      ox = (W / 2) % cell; oy = top % cell;
      // How visible each point may be: none near the copy, rising with
      // distance, and fading at the edges.
      reach = new Float32Array(cols * rows);
      for (var c = 0; c < cols; c++) for (var k = 0; k < rows; k++) {
        var x = ox + c * cell, y = oy + k * cell, v = 1;
        copy.forEach(function (b) {
          var dx = Math.max(b.x0 - x, 0, x - b.x1), dy = Math.max(b.y0 - y, 0, y - b.y1);
          v = Math.min(v, smooth((Math.hypot(dx, dy) - b.pad) / feather));
        });
        var edges = smooth(Math.min(x, W - x) / (W * 0.07)) * smooth((bottom - y) / 90);
        reach[k * cols + c] = y > bottom ? 0 : v * edges * smooth((y - 20) / 40);
      }
      lanes = [];
      // The dots never move, so draw them once here and copy them each frame.
      dots.width = canvas.width; dots.height = canvas.height;
      var d = dots.getContext("2d");
      d.setTransform(dpr, 0, 0, dpr, 0, 0);
      for (c = 0; c < cols; c++) for (k = 0; k < rows; k++) {
        v = seen(c, k);
        if (v > 0.01) { d.fillStyle = "rgba(255,255,255," + 0.12 * v + ")"; d.beginPath(); d.arc(px(c), py(k), 0.9, 0, Math.PI * 2); d.fill(); }
      }
    }
    // The builder's own story: results flowing out of a query. A few lanes
    // run out from the copy on each side, along the dot grid. Data leaves
    // the query along them and passes round filter nodes: what matches takes
    // a colour from the brand gradient and runs on to the edge, the rest
    // greys out and fades at the node.
    var lanes = [], packets = [], spawnIn = 0;
    function seen(c, k) { return c >= 0 && c < cols && k >= 0 && k < rows ? reach[k * cols + c] : 0; }
    function seenAt(x, y) { return seen(Math.round((x - ox) / cell), Math.round((y - oy) / cell)); }
    function px(c) { return ox + c * cell; }
    function py(k) { return oy + k * cell; }
    function layout() {
      lanes = []; packets = [];
      var half = copy.reduce(function (m, b) { return Math.max(m, W / 2 - b.x0, b.x1 - W / 2); }, 260);
      var k0 = Math.ceil((top - 30 - oy) / cell), k1 = Math.floor((bottom - 70 - oy) / cell);
      [-1, 1].forEach(function (side) {
        var start = W / 2 + side * (half + 30);
        for (var k = k0; k <= k1; k += 3) {
          if (Math.random() < 0.25) continue;
          var nodes = [], c = Math.round((start - ox) / cell) + side * (3 + Math.floor(Math.random() * 3));
          while (nodes.length < 2) {
            if (seen(c, k) > 0.6) nodes.push(px(c));
            c += side * (5 + Math.floor(Math.random() * 4));
            if (c < 1 || c > cols - 2) break;
          }
          if (nodes.length) lanes.push({ side: side, y: py(k), x0: start, nodes: nodes.map(function (x) { return { x: x, flash: 0, colour: "255,255,255" }; }) });
        }
      });
    }
    function drawBuilder(dt) {
      if (!lanes.length) layout();
      if (dots.width && dots.height) ctx.drawImage(dots, 0, 0, W, H);
      // The lanes: faint lines from the copy to the edge.
      lanes.forEach(function (l) {
        var end = l.side < 0 ? 0 : W;
        var g = ctx.createLinearGradient(l.x0, 0, end, 0);
        g.addColorStop(0, "rgba(255,255,255,0)"); g.addColorStop(0.25, "rgba(255,255,255,0.06)"); g.addColorStop(1, "rgba(255,255,255,0)");
        ctx.strokeStyle = g; ctx.lineWidth = 1;
        ctx.beginPath(); ctx.moveTo(l.x0, l.y + 0.5); ctx.lineTo(end, l.y + 0.5); ctx.stroke();
        l.nodes.forEach(function (n) {
          n.flash = Math.max(0, n.flash - dt * 1.6);
          var v = seenAt(n.x, l.y);
          ctx.lineWidth = 1;
          ctx.strokeStyle = "rgba(" + n.colour + "," + (0.18 + 0.6 * n.flash) * v + ")";
          ctx.beginPath(); ctx.arc(n.x, l.y, 4 + 2 * n.flash, 0, Math.PI * 2); ctx.stroke();
        });
      });
      spawnIn -= dt;
      if (spawnIn <= 0 && lanes.length) {
        spawnIn = rand(0.12, 0.3);
        var l = lanes[Math.floor(Math.random() * lanes.length)];
        packets.push({ lane: l, x: l.x0, v: rand(70, 120), next: 0, colour: null, dying: 0 });
      }
      packets.forEach(function (p) {
        var l = p.lane;
        p.x += l.side * p.v * dt;
        var n = l.nodes[p.next];
        if (n && (p.x - n.x) * l.side >= 0) {
          p.next++;
          if (p.colour === null) {
            if (Math.random() < 0.45) { p.colour = shade().join(","); n.colour = p.colour; n.flash = 1; p.v *= 1.3; }
            else p.dying = 0.001;
          } else { n.colour = p.colour; n.flash = Math.max(n.flash, 0.6); }
        }
        if (p.dying > 0) p.dying += dt * 2.2;
        var v = seenAt(p.x, l.y) * (1 - Math.min(1, p.dying));
        if (v < 0.01) return;
        var rgb = p.colour || "255,255,255", a = p.colour ? 0.95 : 0.4;
        var tail = p.colour ? 34 : 18;
        var g = ctx.createLinearGradient(p.x - l.side * tail, 0, p.x, 0);
        g.addColorStop(0, "rgba(" + rgb + ",0)"); g.addColorStop(1, "rgba(" + rgb + "," + a * v + ")");
        ctx.strokeStyle = g; ctx.lineWidth = p.colour ? 1.5 : 1;
        ctx.beginPath(); ctx.moveTo(p.x - l.side * tail, l.y + 0.5); ctx.lineTo(p.x, l.y + 0.5); ctx.stroke();
        ctx.fillStyle = "rgba(" + rgb + "," + a * v + ")";
        ctx.beginPath(); ctx.arc(p.x, l.y + 0.5, p.colour ? 1.8 : 1.2, 0, Math.PI * 2); ctx.fill();
      });
      packets = packets.filter(function (p) { return p.dying < 1 && p.x > -40 && p.x < W + 40; });
    }
    function frame(now) {
      // About 30 frames a second is plenty for this and halves the work.
      if (running && now - last < 30) { raf = requestAnimationFrame(frame); return; }
      var dt = Math.min((now - last) / 1000, 0.05); last = now;
      ctx.clearRect(0, 0, W, H);
      drawBuilder(dt);
      if (running) raf = requestAnimationFrame(frame);
    }
    var running = false, onScreen = true;
    function sync() {
      var go = !motion.matches && onScreen && !document.hidden;
      if (go && !running) { running = true; last = performance.now(); raf = requestAnimationFrame(frame); }
      if (!go && running) { running = false; cancelAnimationFrame(raf); }
    }
    var watch = new IntersectionObserver(function (entries) {
      onScreen = entries[0].isIntersecting; sync();
    });
    watch.observe(canvas);
    document.addEventListener("visibilitychange", sync);
    motion.addEventListener("change", sync);
    setup();
    frame(last);
    sync();
    var onResize = function () { setup(); if (!running) frame(performance.now()); };
    window.addEventListener("resize", onResize);
    return function () {
      running = false; cancelAnimationFrame(raf); watch.disconnect();
      document.removeEventListener("visibilitychange", sync);
      motion.removeEventListener("change", sync);
      window.removeEventListener("resize", onResize);
    };
  }
`)

@react.component
let make = (~resetKey: string) => {
  let canvas = React.useRef(Nullable.null)
  React.useEffect1(() =>
    switch canvas.current->Nullable.toOption {
    | Some(el) => Some(draw(el))
    | None => None
    }
  , [resetKey])
  <canvas
    ref={ReactDOM.Ref.domRef(canvas)}
    className="pointer-events-none absolute inset-0 hidden h-full w-full lg:block"
    ariaHidden=true
  />
}
