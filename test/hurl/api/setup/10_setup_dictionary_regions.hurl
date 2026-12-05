# GET setup/dictionary/regions
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].id" exists
jsonpath "$[*].code_region" exists
jsonpath "$[*].name" exists
jsonpath "$[*].fk_pays" exists

# GET sorted setup/dictionary/regions ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions?sortfield=code_region&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code_region" exists

# GET reverse sorted setup/dictionary/regions DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions?sortfield=code_region&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code_region" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with country filter that should give no answer
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions?country=99999999
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 0

# GET with name filter that should give no answer
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions?filter=zzzhurlzzz
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 0

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions?sqlfilters=invalidfilter
HTTP 400

# GET first region
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$[0].id" exists
[Captures]
region-id: jsonpath "$[0].id"
region-code: jsonpath "$[0].code_region"

# GET region by captured id
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions/{{region-id}}
HTTP 200
[Asserts]
jsonpath "$.id" exists
jsonpath "$.code_region" == {{region-code}}

# GET region by id 0 - returns the first region row (same as id 1);
# the region fetch falls back to the first row for id 0
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions/0
HTTP 200
[Asserts]
jsonpath "$.id" == "1"

# GET region with negative id - not found
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions/-1
HTTP 404
{"error":{"code":404,"message":"Not Found: Region not found"}}

# GET region with unknown big id
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions/99999999
HTTP 404
{"error":{"code":404,"message":"Not Found: Region not found"}}

# GET region by captured code
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions/byCode/{{region-code}}
HTTP 200
[Asserts]
jsonpath "$.id" == {{region-id}}
jsonpath "$.code_region" == {{region-code}}

# GET region with empty code
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions/byCode/
HTTP 400
{"error":{"code":400,"message":"Bad Request: invalid value specified for `id`"}}

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/regions
{}
HTTP 405

# PUT - route regions/{id} matches but no PUT handler exists
PUT http://{{hostnport}}/api/index.php/setup/dictionary/regions/0
{}
HTTP 404

# DELETE - route regions/{id} matches but no DELETE handler exists
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/regions/0
HTTP 404

# GET setup/dictionary/regions DOLAPIENTITY: 1
GET http://{{hostnport}}/api/index.php/setup/dictionary/regions
DOLAPIENTITY: 1
HTTP 200
