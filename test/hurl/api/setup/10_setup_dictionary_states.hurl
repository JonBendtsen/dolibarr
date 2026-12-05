# GET setup/dictionary/states
GET http://{{hostnport}}/api/index.php/setup/dictionary/states
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].id" exists
jsonpath "$[*].code_departement" exists
jsonpath "$[*].name" exists
jsonpath "$[*].fk_pays" exists

# GET sorted setup/dictionary/states ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/states?sortfield=code_departement&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code_departement" exists

# GET reverse sorted setup/dictionary/states DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/states?sortfield=code_departement&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code_departement" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/states?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with country filter that should give no answer
GET http://{{hostnport}}/api/index.php/setup/dictionary/states?country=99999999
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 0

# GET with name filter that should give no answer
GET http://{{hostnport}}/api/index.php/setup/dictionary/states?filter=zzzhurlzzz
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 0

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/states?sqlfilters=invalidfilter
HTTP 400

# GET first state
GET http://{{hostnport}}/api/index.php/setup/dictionary/states?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$[0].id" exists
[Captures]
state-id: jsonpath "$[0].id"
state-code: jsonpath "$[0].code_departement"

# GET state by captured id
GET http://{{hostnport}}/api/index.php/setup/dictionary/states/{{state-id}}
HTTP 200
[Asserts]
jsonpath "$.id" exists
jsonpath "$.code_departement" == {{state-code}}

# GET state with negative id - returns an all-null object instead of
# 404 (upstream candidate: Cstate fetch does not reject negative ids)
GET http://{{hostnport}}/api/index.php/setup/dictionary/states/-1
HTTP 200
[Asserts]
jsonpath "$.id" == null
jsonpath "$.name" == ""

# GET state with unknown big id - returns an all-null object instead
# of 404 (same upstream candidate as the negative id case)
GET http://{{hostnport}}/api/index.php/setup/dictionary/states/99999999
HTTP 200
[Asserts]
jsonpath "$.id" == null
jsonpath "$.name" == ""

# GET state by captured code
GET http://{{hostnport}}/api/index.php/setup/dictionary/states/byCode/{{state-code}}
HTTP 200
[Asserts]
jsonpath "$.id" == {{state-id}}
jsonpath "$.code_departement" == {{state-code}}

# GET state with empty code
GET http://{{hostnport}}/api/index.php/setup/dictionary/states/byCode/
HTTP 400
{"error":{"code":400,"message":"Bad Request: invalid value specified for `id`"}}

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/states
{}
HTTP 405

# PUT - route states/{id} matches but no PUT handler exists
PUT http://{{hostnport}}/api/index.php/setup/dictionary/states/0
{}
HTTP 404

# DELETE - route states/{id} matches but no DELETE handler exists
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/states/0
HTTP 404

# GET setup/dictionary/states DOLAPIENTITY: 1
GET http://{{hostnport}}/api/index.php/setup/dictionary/states
DOLAPIENTITY: 1
HTTP 200
