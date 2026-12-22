#!/usr/bin/env bash
set -euo pipefail
url=http://127.0.0.1:18083
curl -fsS --max-time 5 "$url/" | grep 'id="item-form"'
api=$url/api/items
curl -fsS --max-time 5 -w '\nGET /api/items HTTP %{http_code}\n' "$api"
item=$(curl -fsS --max-time 5 --json '{"title":"Книга","price":500}' "$api")
id=$(jq -er '.id | numbers' <<< "$item")
trap 'curl -fsS --max-time 5 -X DELETE -w "DELETE HTTP %{http_code}\n" "$api/$id"' EXIT
curl -fsS --max-time 5 "$api" | jq -e --argjson id "$id" '.[] | select(.id == $id and .title == "Книга" and .price == 500)'
