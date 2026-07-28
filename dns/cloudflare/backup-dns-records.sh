#!/usr/bin/env bash
set -euo pipefail

# --- Resolve script directory ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- Load configuration from .env ---
source "$SCRIPT_DIR/.env"

# --- Backup directory and files ---
BACKUP_DIR="$SCRIPT_DIR/backups"
mkdir -p "$BACKUP_DIR"

DATE=$(date +%Y%m%d)
JSON_BACKUP="$BACKUP_DIR/${DATE}-cloudflare-dns-backup.json"
ZONE_BACKUP="$BACKUP_DIR/${DATE}-cloudflare-dns-backup.zone"

# --- Fetch all DNS records (handle pagination) ---
page=1
all_records=()

while true; do
  response=$(curl -s -X GET \
    "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/dns_records?page=$page&per_page=100" \
    -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" \
    -H "Content-Type: application/json")

  success=$(echo "$response" | jq -r '.success')
  if [ "$success" != "true" ]; then
    echo "API error: $(echo "$response" | jq -r '.errors')"
    exit 1
  fi

  records=$(echo "$response" | jq -c '.result[]')
  if [ -z "$records" ]; then
    break
  fi

  while IFS= read -r record; do
    all_records+=("$record")
  done <<< "$records"

  total_pages=$(echo "$response" | jq -r '.result_info.total_pages')
  if [ "$page" -ge "$total_pages" ]; then
    break
  fi
  ((page++))
done

# --- Save JSON backup (for API restore) ---
{
  echo '{'
  echo '  "zone_name": "shilongjaycui.com",'
  echo '  "backup_date": "'"$(date -Iseconds)"'",'
  echo '  "records": ['
  first=true
  for record in "${all_records[@]}"; do
    if [ "$first" = true ]; then
      first=false
    else
      echo ','
    fi
      echo "$record" | jq -c 'del(.id, .zone_id, .created_on, .modified_on, .meta, .proxiable, .comment_modified_on, .settings, .tags, .comment)'
  done
  echo ''
  echo '  ]'
  echo '}'
} > "$JSON_BACKUP"

# --- Save BIND zone file (portable, human-readable) ---
{
  echo "\$ORIGIN shilongjaycui.com."
  echo "\$TTL 3600"
  echo ""
} > "$ZONE_BACKUP"

for record in "${all_records[@]}"; do
  type=$(echo "$record" | jq -r '.type')
  name=$(echo "$record" | jq -r '.name')
  content=$(echo "$record" | jq -r '.content')
  ttl=$(echo "$record" | jq -r '.ttl')
  proxied=$(echo "$record" | jq -r '.proxied // false')

  if [ "$name" = "shilongjaycui.com" ]; then
    bind_name="@"
  else
    bind_name="${name%.shilongjaycui.com}"
  fi

  if [ "$ttl" = "1" ] || [ "$ttl" = "null" ]; then
    ttl=3600
  fi

  case "$type" in
    A|AAAA|CNAME|NS)
      content="${content%.}"
      echo "$bind_name  $ttl  IN  $type  $content" >> "$ZONE_BACKUP"
      ;;
    MX)
      priority=$(echo "$record" | jq -r '.priority')
      content="${content%.}"
      echo "$bind_name  $ttl  IN  MX  $priority $content" >> "$ZONE_BACKUP"
      ;;
    TXT)
      # Strip existing quotes from API response, then add our own
      content="${content#\"}"
      content="${content%\"}"
      echo "$bind_name  $ttl  IN  TXT  \"$content\"" >> "$ZONE_BACKUP"
      ;;
    CAA)
      flags=$(echo "$record" | jq -r '.data.flags // 0')
      tag=$(echo "$record" | jq -r '.data.tag // "issue"')
      value=$(echo "$record" | jq -r '.data.value // ""')
      echo "$bind_name  $ttl  IN  CAA  $flags $tag \"$value\"" >> "$ZONE_BACKUP"
      ;;
    SRV)
      priority=$(echo "$record" | jq -r '.priority // 0')
      weight=$(echo "$record" | jq -r '.data.weight // 0')
      port=$(echo "$record" | jq -r '.data.port // 0')
      target=$(echo "$record" | jq -r '.data.target // ""')
      target="${target%.}"
      echo "$bind_name  $ttl  IN  SRV  $priority $weight $port $target" >> "$ZONE_BACKUP"
      ;;
    *)
      echo "$bind_name  $ttl  IN  $type  $content" >> "$ZONE_BACKUP"
      ;;
  esac
done

record_count=${#all_records[@]}
echo "Backup complete: $record_count records"
echo "  JSON: $JSON_BACKUP (for API restore)"
echo "  ZONE: $ZONE_BACKUP (portable BIND format)"
