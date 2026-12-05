# GET setup/dictionary/legal_form
GET http://{{hostnport}}/api/index.php/setup/dictionary/legal_form
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].rowid" exists
jsonpath "$[*].code" exists
jsonpath "$[*].libelle" exists
jsonpath "$[*].fk_pays" exists

# GET sorted setup/dictionary/legal_form ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/legal_form?sortfield=rowid&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET reverse sorted setup/dictionary/legal_form DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/legal_form?sortfield=rowid&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/legal_form?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with country filter that should give no answer
GET http://{{hostnport}}/api/index.php/setup/dictionary/legal_form?country=99999999
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 0

# GET with active=0
GET http://{{hostnport}}/api/index.php/setup/dictionary/legal_form?active=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/legal_form?sqlfilters=invalidfilter
HTTP 400

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/legal_form
{}
HTTP 405

# PUT - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/dictionary/legal_form
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/legal_form
HTTP 405
