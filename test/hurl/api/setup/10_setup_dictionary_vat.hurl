# GET setup/dictionary/vat - defaults to company country (fk_country=-1)
GET http://{{hostnport}}/api/index.php/setup/dictionary/vat
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].rowid" exists
jsonpath "$[*].code" exists
jsonpath "$[*].taux" exists
jsonpath "$[*].fk_pays" exists

# GET sorted setup/dictionary/vat ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/vat?sortfield=taux&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].taux" exists

# GET reverse sorted setup/dictionary/vat DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/vat?sortfield=taux&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].taux" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/vat?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with fk_country=0 - all countries
GET http://{{hostnport}}/api/index.php/setup/dictionary/vat?fk_country=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with fk_country that should give no answer
GET http://{{hostnport}}/api/index.php/setup/dictionary/vat?fk_country=99999999
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 0

# GET with active=-1 - all including inactive
GET http://{{hostnport}}/api/index.php/setup/dictionary/vat?active=-1
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/vat?sqlfilters=invalidfilter
HTTP 400

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/vat
{}
HTTP 405

# PUT - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/dictionary/vat
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/vat
HTTP 405

# GET setup/dictionary/vat DOLAPIENTITY: 1
GET http://{{hostnport}}/api/index.php/setup/dictionary/vat
DOLAPIENTITY: 1
HTTP 200
