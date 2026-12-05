# GET setup/dictionary/thirdparty_types
GET http://{{hostnport}}/api/index.php/setup/dictionary/thirdparty_types
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].id" exists
jsonpath "$[*].code" exists
jsonpath "$[*].label" exists
jsonpath "$[*].active" exists

# GET sorted setup/dictionary/thirdparty_types ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/thirdparty_types?sortfield=code&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET reverse sorted setup/dictionary/thirdparty_types DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/thirdparty_types?sortfield=code&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/thirdparty_types?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with active=0
GET http://{{hostnport}}/api/index.php/setup/dictionary/thirdparty_types?active=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/thirdparty_types?sqlfilters=invalidfilter
HTTP 400

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/thirdparty_types
{}
HTTP 405

# PUT - route matches the GET list but no PUT handler exists
PUT http://{{hostnport}}/api/index.php/setup/dictionary/thirdparty_types
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/thirdparty_types
HTTP 405

# GET setup/dictionary/thirdparty_types DOLAPIENTITY: 1
GET http://{{hostnport}}/api/index.php/setup/dictionary/thirdparty_types
DOLAPIENTITY: 1
HTTP 200
