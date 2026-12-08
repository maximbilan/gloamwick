#!/bin/bash
# EC2 boot script (Amazon Linux 2023, arm64). launch.sh fills in __BUCKET__.
set -euxo pipefail
# Hard stop: the instance switches itself off after 4 hours and, because launch.sh sets
# InstanceInitiatedShutdownBehavior=terminate, is deleted. Nothing can keep it running longer.
shutdown -h +240

dnf install -y git tmux jq tar xz python3-pip
pip3 install aws-bedrock-token-generator
useradd -m agent

# Zig: newest stable release for aarch64-linux from ziglang.org
url=$(curl -fsSL https://ziglang.org/download/index.json | python3 -c '
import json, sys
d = json.load(sys.stdin)
v = sorted((k for k in d if k != "master"), key=lambda s: [int(x) for x in s.split(".")])[-1]
print(d[v]["aarch64-linux"]["tarball"])')
curl -fsSL "$url" | tar -xJ -C /opt
ln -sf /opt/zig-*/zig /usr/local/bin/zig

# Kimi Code CLI from npm; it needs Node >= 22.19. (The official install.sh failed on 12-08: its
# version URL answered with a 302 page.) The skipped postinstall only migrates an older kimi CLI.
dnf install -y nodejs24 nodejs24-npm
npm-24 install -g @moonshot-ai/kimi-code
kimi --version

# The clock, hook and recorder
mkdir -p /opt/keeper/state
aws s3 cp "s3://__BUCKET__/keeper/" /opt/keeper/ --recursive --only-show-errors
chmod +x /opt/keeper/*.sh
echo "__BUCKET__" > /opt/keeper/state/bucket
chown -R agent:agent /opt/keeper/state
sudo -u agent mkdir -p /home/agent/.kimi-code
cp /opt/keeper/kimi-config.toml /home/agent/.kimi-code/config.toml
chown agent:agent /home/agent/.kimi-code/config.toml
echo 'export AWS_REGION=us-east-1 PATH=$HOME/.local/bin:$PATH' >> /home/agent/.bashrc
touch /opt/keeper/state/BOOTED
