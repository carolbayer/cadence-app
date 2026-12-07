import type { CapacitorConfig } from "@capacitor/cli";

// The Cadence phone app opens the live site, so anything published in Lovable shows up in the
// app straight away with no new store version. www/ is only the page shown if the site can't load.
const config: CapacitorConfig = {
  appId: "app.mydailycadence.cadence",
  appName: "Cadence",
  webDir: "www",
  server: {
    url: "https://clients.mydailycadence.app",
    // Only Cadence itself opens inside the app; every other link opens in the phone's browser.
    allowNavigation: ["clients.mydailycadence.app"],
    errorPath: "offline.html",
  },
  ios: {
    contentInset: "automatic",
    limitsNavigationsToAppBoundDomains: false,
  },
  plugins: {
    SplashScreen: {
      launchShowDuration: 1200,
      backgroundColor: "#FAF9F6",
      showSpinner: false,
    },
  },
};

export default config;
