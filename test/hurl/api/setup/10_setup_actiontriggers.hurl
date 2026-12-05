# GET setup/actiontriggers
GET http://{{hostnport}}/api/index.php/setup/actiontriggers
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].id" exists
jsonpath "$[*].elementtype" exists
jsonpath "$[*].code" exists
jsonpath "$[*].label" exists
jsonpath "$[*].description" exists
jsonpath "$[*].rang" exists

# GET sorted setup/actiontriggers ASC
GET http://{{hostnport}}/api/index.php/setup/actiontriggers?sortfield=t.rowid&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].id" exists

# GET reverse sorted setup/actiontriggers DESC
GET http://{{hostnport}}/api/index.php/setup/actiontriggers?sortfield=t.rowid&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].id" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/actiontriggers?limit=100&page=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with small limit
GET http://{{hostnport}}/api/index.php/setup/actiontriggers?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with elementtype filter that should give no answer
GET http://{{hostnport}}/api/index.php/setup/actiontriggers?elementtype=foobar
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 0

# GET with elementtype=thirdparty (mapped internally to societe)
GET http://{{hostnport}}/api/index.php/setup/actiontriggers?elementtype=thirdparty
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].elementtype" exists

# GET with lang
GET http://{{hostnport}}/api/index.php/setup/actiontriggers?lang=en_US
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].label" exists

# GET with valid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/actiontriggers?sqlfilters=(t.rowid:>=:0)
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/actiontriggers?sqlfilters=invalidfilter
HTTP 400

# POST {} - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/actiontriggers
{}
HTTP 405

# PUT {} - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/actiontriggers
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/actiontriggers
HTTP 405

# GET setup/actiontriggers DOLAPIENTITY: 1
GET http://{{hostnport}}/api/index.php/setup/actiontriggers
DOLAPIENTITY: 1
HTTP 200
