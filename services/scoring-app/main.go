package main

import (
	"encoding/json"
	"log"
	"math"
	"net/http"
	"os"
	"time"
)

type PaymentReq struct {
	TransactionID string  `json:"transaction_id"`
	Amount        float64 `json:"amount"`
	Merchant      string  `json:"merchant"`
}

type PaymentResp struct {
	TransactionID string  `json:"transaction_id"`
	RiskScore     float64 `json:"risk_score"`
	Decision      string  `json:"decision"`
	Pod           string  `json:"pod"`
	Timestamp     string  `json:"timestamp"`
}

func main() {
	hostname, _ := os.Hostname()
	mux := http.NewServeMux()

	mux.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		w.Write([]byte("OK"))
	})

	mux.HandleFunc("/v1/payments", func(w http.ResponseWriter, r *http.Request) {
		var req PaymentReq
		_ = json.NewDecoder(r.Body).Decode(&req)
		if req.TransactionID == "" {
			req.TransactionID = "tx-demo"
		}

		// Cálculo ligero de scoring para simular carga de CPU en pruebas k6/hey
		acc := 0.0
		for i := 1; i <= 150000; i++ {
			acc += math.Sqrt(float64(i))
		}
		_ = acc

		score := 0.12
		decision := "APPROVED"
		if req.Amount > 5000 {
			score = 0.91
			decision = "FRAUD_ALERT"
		}

		resp := PaymentResp{
			TransactionID: req.TransactionID,
			RiskScore:     score,
			Decision:      decision,
			Pod:           hostname,
			Timestamp:     time.Now().UTC().Format(time.RFC3339),
		}
		log.Printf("tx=%s amount=%.2f score=%.2f decision=%s pod=%s",
			req.TransactionID, req.Amount, score, decision, hostname)

		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(resp)
	})

	log.Println("Scoring App escuchando en :8080")
	log.Fatal(http.ListenAndServe(":8080", mux))
}