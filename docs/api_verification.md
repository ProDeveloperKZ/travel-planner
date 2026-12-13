# API Verification Before Dart Implementation

## 1. Public Catalogue API — `https://countries.dev`

Command: `curl -sS -i https://countries.dev/name/japan`

```http
HTTP/2 200 
date: Sun, 13 Dec 2026 11:16:34 GMT
content-type: application/json
access-control-allow-methods: GET, OPTIONS
access-control-allow-origin: *
cache-control: public, max-age=3600, s-maxage=86400, stale-while-revalidate=604800
vary: rsc, next-router-state-tree, next-router-prefetch, next-router-segment-prefetch
cf-cache-status: DYNAMIC
speculation-rules: "/cdn-cgi/speculation"
report-to: {"group":"cf-nel","max_age":604800,"endpoints":[{"url":"https://a.nel.cloudflare.com/report/v4?s=88Kpo9shLIzPDA9dbm0v%2Fj3GBbb2tCRbJTTiMQ%2BqR5CqKmf0hPG%2BJWlKuJY45ZsG68BJ4NehHAvlHaGOGl%2F%2F3nym8Fcka7tt8xbIxNXQdoTTl3fC55MRWl5Dh04ztUXF"}]}
nel: {"report_to":"cf-nel","success_fraction":0.0,"max_age":604800}
server: cloudflare
cf-ray: a6948eb4c832f17e-WAW
alt-svc: h3=":443"; ma=86400

[
  {
    "area": 377930,
    "cioc": "JPN",
    "flag": "🇯🇵",
    "gini": 32.9,
    "name": "Japan",
    "flags": {
      "png": "https://flagcdn.com/w320/jp.png",
      "svg": "https://flagcdn.com/jp.svg"
    },
    "latlng": [
      36,
      138
    ],
    "region": "Asia",
    "capital": "Tokyo",
    "demonym": "Japanese",
    "languages": [
      {
        "name": "Japanese",
        "iso639_1": "ja",
        "iso639_2": "jpn",
        "nativeName": "日本語 (にほんご)"
      }
    ],
    "subregion": "Eastern Asia",
    "timezones": [
      "UTC+09:00"
    ],
    "alpha2Code": "JP",
    "alpha3Code": "JPN",
    "currencies": [
      {
        "code": "JPY",
        "name": "Japanese yen",
        "symbol": "¥"
      }
    ],
    "nativeName": "日本",
    "population": 125836021,
    "independent": true,
    "numericCode": "392",
    "callingCodes": [
      "81"
    ],
    "topLevelDomain": [
      ".jp"
    ],
    "populationDensity": 332.96
  }
]
```

## 2. CRUD Backend — `http://localhost:3000` (`mock/server.mjs` + `mock/db.json`)

### `GET /trips`
```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8
Access-Control-Allow-Origin: *
Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS
Access-Control-Allow-Headers: Content-Type, Authorization
Date: Sun, 13 Dec 2026 11:16:34 GMT
Connection: keep-alive
Keep-Alive: timeout=5
Transfer-Encoding: chunked

[
  {
    "id": "1",
    "title": "Cherry Blossom Kyoto",
    "country": "Japan",
    "countryCode": "JPN",
    "startDate": "2027-04-02",
    "endDate": "2027-04-12",
    "budget": 2400,
    "status": "planned",
    "rating": 5,
    "notes": "JR Pass, Fushimi Inari early morning walk, Arashiyama bamboo grove."
  },
  {
    "id": "2",
    "title": "Rome & Florence Heritage",
    "country": "Italy",
    "countryCode": "ITA",
    "startDate": "2027-05-14",
    "endDate": "2027-05-21",
    "budget": 1850,
    "status": "booked",
    "rating": 5,
    "notes": "Colosseum timed entry and Uffizi Gallery morning slot."
  },
  {
    "id": "3",
    "title": "Seoul Street Food Week",
    "country": "South Korea",
    "countryCode": "KOR",
    "startDate": "2026-10-05",
    "endDate": "2026-10-11",
    "budget": 1450,
    "status": "completed",
    "rating": 4,
    "notes": "Gwangjang Market, Bukchon Hanok Village, Namsan evening view."
  },
  {
    "id": "4",
    "title": "Norwegian Fjords Cruise",
    "country": "Norway",
    "countryCode": "NOR",
    "startDate": "2027-07-03",
    "endDate": "2027-07-10",
    "budget": 3100,
    "status": "planned",
    "rating": 5,
    "notes": "Flamsbana railway and Geirangerfjord kayak tour."
  },
  {
    "id": "5",
    "title": "Cappadocia Balloon Weekend",
    "country": "Turkey",
    "countryCode": "TUR",
    "startDate": "2026-09-18",
    "endDate": "2026-09-22",
    "budget": 980,
    "status": "completed",
    "rating": 5,
    "notes": "Goreme sunrise launch and Uchisar castle sunset."
  }
]
```

### `POST /trips` (HTTP 201)
```http
HTTP/1.1 201 Created
Content-Type: application/json; charset=utf-8
Access-Control-Allow-Origin: *
Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS
Access-Control-Allow-Headers: Content-Type, Authorization
Date: Sun, 13 Dec 2026 11:16:34 GMT
Connection: keep-alive
Keep-Alive: timeout=5
Transfer-Encoding: chunked

{
  "title": "Zurich Lake Loop",
  "country": "Switzerland",
  "countryCode": "CHE",
  "startDate": "2027-08-01",
  "endDate": "2027-08-06",
  "budget": 2900,
  "status": "planned",
  "rating": 5,
  "notes": "Old town and lake ferry.",
  "id": "6"
}
```

### `PUT /trips/6` (HTTP 200)
```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8
Access-Control-Allow-Origin: *
Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS
Access-Control-Allow-Headers: Content-Type, Authorization
Date: Sun, 13 Dec 2026 11:16:34 GMT
Connection: keep-alive
Keep-Alive: timeout=5
Transfer-Encoding: chunked

{
  "title": "Zurich Lake Loop",
  "country": "Switzerland",
  "countryCode": "CHE",
  "startDate": "2027-08-01",
  "endDate": "2027-08-06",
  "budget": 3050,
  "status": "booked",
  "rating": 5,
  "notes": "Old town and lake ferry.",
  "id": "6"
}
```

### `DELETE /trips/6` (HTTP 200)
```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8
Access-Control-Allow-Origin: *
Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS
Access-Control-Allow-Headers: Content-Type, Authorization
Date: Sun, 13 Dec 2026 11:16:34 GMT
Connection: keep-alive
Keep-Alive: timeout=5
Transfer-Encoding: chunked

{
  "title": "Zurich Lake Loop",
  "country": "Switzerland",
  "countryCode": "CHE",
  "startDate": "2027-08-01",
  "endDate": "2027-08-06",
  "budget": 3050,
  "status": "booked",
  "rating": 5,
  "notes": "Old town and lake ferry.",
  "id": "6"
}
```
