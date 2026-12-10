$ip = kubectl get svc scoring-svc -n prod-fraud -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
$url = "http://" + $ip + "/v1/payments"
$body = '{"transaction_id":"tx-load","amount":6500,"merchant":"StressTest"}'

1..6 | ForEach-Object -Parallel {
    for ($i = 0; $i -lt 300; $i++) {
        try {
            Invoke-RestMethod -Method Post -Uri $using:url -ContentType "application/json" -Body $using:body | Out-Null
        } catch {}
    }
} -ThrottleLimit 6