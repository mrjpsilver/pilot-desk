// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html";
// Establish Phoenix Socket and LiveView configuration.
import { Socket } from "phoenix";
import { LiveSocket } from "phoenix_live_view";
import { hooks as colocatedHooks } from "phoenix-colocated/pilot_desk";
import topbar from "../vendor/topbar";

// TradingChart hook - Following TradingView Lightweight Charts docs
// https://tradingview.github.io/lightweight-charts/tutorials/demos/realtime-updates
const TradingChart = {
  mounted() {
    // Register event handlers for chart updates
    this.handleEvent("update-chart", ({ data }) => {
      this.updateChartData(data);
    });

    this.handleEvent("realtime-update", ({ candle }) => {
      if (this.series && this.chart) {
        this.series.update(candle);
      }
    });

    // Load library and initialize chart
    this.loadLibraryAndInit();
  },

  loadLibraryAndInit() {
    if (window.LightweightCharts) {
      this.createChart();
    } else {
      const script = document.createElement("script");
      script.src =
        "https://unpkg.com/lightweight-charts@4.1.1/dist/lightweight-charts.standalone.production.js";
      script.onload = () => this.createChart();
      script.onerror = () =>
        console.error("Failed to load LightweightCharts library");
      document.head.appendChild(script);
    }
  },

  createChart() {
    const chartData = JSON.parse(this.el.dataset.chartData || "[]");

    if (chartData.length === 0) {
      console.error("No chart data available");
      return;
    }

    // Destroy existing chart if any
    if (this.chart) {
      this.chart.remove();
    }

    // Create chart instance
    this.chart = window.LightweightCharts.createChart(this.el, {
      width: this.el.clientWidth,
      height: 600,
      layout: {
        background: { color: "transparent" },
        textColor: "#9CA3AF",
      },
      grid: {
        vertLines: { color: "#374151" },
        horzLines: { color: "#374151" },
      },
      crosshair: {
        mode: window.LightweightCharts.CrosshairMode.Normal,
      },
      timeScale: {
        timeVisible: true,
        secondsVisible: false,
      },
    });

    // Add candlestick series
    this.series = this.chart.addCandlestickSeries({
      upColor: "#10B981",
      downColor: "#EF4444",
      borderVisible: false,
      wickUpColor: "#10B981",
      wickDownColor: "#EF4444",
    });

    // Set initial data
    this.series.setData(chartData);
    this.chart.timeScale().fitContent();

    // Handle window resize
    if (this.resizeObserver) {
      this.resizeObserver.disconnect();
    }
    this.resizeObserver = new ResizeObserver(() => {
      if (this.chart) {
        this.chart.applyOptions({ width: this.el.clientWidth });
      }
    });
    this.resizeObserver.observe(this.el);
  },

  updateChartData(data) {
    if (!this.series || !this.chart) {
      console.error("Chart not initialized, recreating...");
      this.createChart();
      return;
    }

    try {
      this.series.setData(data);
      this.chart.timeScale().fitContent();
    } catch (error) {
      console.error("Error updating chart:", error);
    }
  },

  destroyed() {
    if (this.resizeObserver) {
      this.resizeObserver.disconnect();
    }
    if (this.chart) {
      this.chart.remove();
    }
  },
};

const csrfToken = document
  .querySelector("meta[name='csrf-token']")
  .getAttribute("content");
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: { _csrf_token: csrfToken },
  hooks: { ...colocatedHooks, TradingChart },
});

// Show progress bar on live navigation and form submits
topbar.config({ barColors: { 0: "#29d" }, shadowColor: "rgba(0, 0, 0, .3)" });
window.addEventListener("phx:page-loading-start", (_info) => topbar.show(300));
window.addEventListener("phx:page-loading-stop", (_info) => topbar.hide());

// connect if there are any LiveViews on the page
liveSocket.connect();

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket;

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener(
    "phx:live_reload:attached",
    ({ detail: reloader }) => {
      // Enable server log streaming to client.
      // Disable with reloader.disableServerLogs()
      reloader.enableServerLogs();

      // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
      //
      //   * click with "c" key pressed to open at caller location
      //   * click with "d" key pressed to open at function component definition location
      let keyDown;
      window.addEventListener("keydown", (e) => (keyDown = e.key));
      window.addEventListener("keyup", (e) => (keyDown = null));
      window.addEventListener(
        "click",
        (e) => {
          if (keyDown === "c") {
            e.preventDefault();
            e.stopImmediatePropagation();
            reloader.openEditorAtCaller(e.target);
          } else if (keyDown === "d") {
            e.preventDefault();
            e.stopImmediatePropagation();
            reloader.openEditorAtDef(e.target);
          }
        },
        true
      );

      window.liveReloader = reloader;
    }
  );
}
