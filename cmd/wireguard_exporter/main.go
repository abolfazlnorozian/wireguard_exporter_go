package main

import (
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"

	"github.com/abolfazlnorozian/wireguard_exporter_go/internal/metrics"
	"github.com/abolfazlnorozian/wireguard_exporter_go/pkg/config"
	"github.com/prometheus/client_golang/prometheus/promhttp"
)

var version = "1.0.0"

func main() {
	cfg := config.ParseFlags(version)

	if cfg.Verbose {
		log.Println("🚀 Starting WireGuard Exporter...")
		log.Printf("   Listen address: %s", cfg.ListenAddress)
		log.Printf("   Metrics path: %s", cfg.MetricsPath)
		log.Printf("   Collection interval: %s", cfg.Interval)
		log.Printf("   Aliases: %v", cfg.Aliases)
	}

	// Register metrics and start collection
	metrics.Register(cfg.Aliases, cfg.Verbose, cfg.Interval)

	// Setup HTTP server
	http.Handle(cfg.MetricsPath, promhttp.Handler())
	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		w.Write([]byte(`<html>
			<head><title>WireGuard Exporter</title></head>
			<body>
			<h1>WireGuard Exporter</h1>
			<p><a href="` + cfg.MetricsPath + `">Metrics</a></p>
			</body>
			</html>`))
	})

	// Health check endpoint
	http.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		w.Write([]byte("OK"))
	})

	// Handle graceful shutdown
	go func() {
		sigChan := make(chan os.Signal, 1)
		signal.Notify(sigChan, syscall.SIGINT, syscall.SIGTERM)
		<-sigChan
		log.Println("🛑 Shutting down WireGuard Exporter...")
		os.Exit(0)
	}()

	log.Printf("✅ WireGuard Exporter listening on %s", cfg.ListenAddress)
	if err := http.ListenAndServe(cfg.ListenAddress, nil); err != nil {
		log.Fatalf("❌ Failed to start HTTP server: %v", err)
	}
}
