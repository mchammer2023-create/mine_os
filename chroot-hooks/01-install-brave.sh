#!/bin/bash
set -euo pipefail

# Phase 4: Install Brave Browser with kid-safe policies
# Runs inside chroot during ISO build

echo "=== Installing Brave Browser with MineOS kid policies ==="

# Install prerequisites
apt-get update
apt-get install -y curl gpg apt-transport-https

# Add Brave's official GPG key
curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg \
    https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg

# Add Brave repository
echo "deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg arch=amd64] https://brave-browser-apt-release.s3.brave.com/ stable main" \
    > /etc/apt/sources.list.d/brave-browser-release.list

# Install Brave
apt-get update
apt-get install -y brave-browser

# Create managed policy directory
mkdir -p /etc/brave/policies/managed

# Write kid-safe policy (root-owned, immutable)
cat > /etc/brave/policies/managed/mineos-kids.json <<'POLICYEOF'
{
  "ForceYouTubeRestrict": 2,
  "ForceGoogleSafeSearch": true,
  "ForceBraveWalletDisabled": true,
  "ForceBraveRewardsDisabled": true,
  "ForceTorDisabled": true,
  "ForceAIChatDisabled": true,
  "IncognitoModeAvailability": 1,
  "DefaultSearchProviderEnabled": true,
  "DefaultSearchProviderName": "Brave Search",
  "DefaultSearchProviderSearchURL": "https://search.brave.com/search?q={searchTerms}",
  "DefaultSearchProviderSuggestURL": "https://api.search.brave.com/suggestions?q={searchTerms}",
  "SafeBrowsingProtectionLevel": 2,
  "BlockThirdPartyCookies": true,
  "CookieControlsMode": 1,
  "PasswordManagerEnabled": false,
  "AutofillCreditCardEnabled": false,
  "AutofillAddressEnabled": false,
  "SyncDisabled": true,
  "MetricsReportingEnabled": false,
  "CrashReportingEnabled": false
}
POLICYEOF

# Set root ownership and immutable flag
chown root:root /etc/brave/policies/managed/mineos-kids.json
chmod 444 /etc/brave/policies/managed/mineos-kids.json
chattr +i /etc/brave/policies/managed/mineos-kids.json 2>/dev/null || true

# Curated kid bookmarks
mkdir -p /etc/brave/policies/recommended
cat > /etc/brave/policies/recommended/bookmarks.json <<'BOOKMARKSEOF'
{
  "ManagedBookmarks": [
    {"name": "YouTube Kids", "url": "https://www.youtubekids.com"},
    {"name": "Kiddle (Kid Search)", "url": "https://www.kiddle.co"},
    {"name": "National Geographic Kids", "url": "https://kids.nationalgeographic.com"},
    {"name": "PBS Kids", "url": "https://pbskids.org"},
    {"name": "Scratch", "url": "https://scratch.mit.edu"},
    {"name": "Code.org", "url": "https://code.org"},
    {"name": "Khan Academy Kids", "url": "https://khanacademykids.org"},
    {"name": "Tynker", "url": "https://www.tynker.com"},
    {"name": "Minecraft Education", "url": "https://education.minecraft.net"},
    {"name": "CoolMath Games", "url": "https://www.coolmathgames.com"}
  ]
}
BOOKMARKSEOF

chown root:root /etc/brave/policies/recommended/bookmarks.json
chmod 444 /etc/brave/policies/recommended/bookmarks.json

echo "=== Brave Browser installed with kid-safe policies ==="