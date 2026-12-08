#!/bin/bash
# Spend on Kimi K3.1 since START (epoch seconds), from Bedrock's CloudWatch token metrics at the
# Global list price per 1M tokens: $4 input, $0.20 cache read, $5 cache write, $20 output.
# Bedrock reports cached tokens apart from InputTokenCount (checked with a test call 12-08).
START=$1
python3 - "$START" <<'EOF'
import sys, json, subprocess, datetime as dt
start = dt.datetime.fromtimestamp(int(sys.argv[1]), dt.timezone.utc)
end = dt.datetime.now(dt.timezone.utc) + dt.timedelta(minutes=5)
q = [{"Id": m.lower(), "MetricStat": {"Metric": {"Namespace": "AWS/Bedrock", "MetricName": m,
      "Dimensions": [{"Name": "ModelId", "Value": "global.moonshotai.kimi-k3.1"}]},
      "Period": 60, "Stat": "Sum"}} for m in ("InputTokenCount", "CacheReadInputTokenCount", "CacheWriteInputTokenCount", "OutputTokenCount")]
out = subprocess.run(["aws", "cloudwatch", "get-metric-data", "--region", "us-east-1",
                      "--start-time", start.isoformat(), "--end-time", end.isoformat(),
                      "--metric-data-queries", json.dumps(q)], capture_output=True, text=True)
try:
    r = {x["Id"]: sum(x["Values"]) for x in json.loads(out.stdout)["MetricDataResults"]}
except Exception:
    print("0"); sys.exit()
usd = (r.get("inputtokencount", 0) * 4 + r.get("cachereadinputtokencount", 0) * 0.2
       + r.get("cachewriteinputtokencount", 0) * 5 + r.get("outputtokencount", 0) * 20) / 1e6
print(f"{usd:.2f}")
EOF
