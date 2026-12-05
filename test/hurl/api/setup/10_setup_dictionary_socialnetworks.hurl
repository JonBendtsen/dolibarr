# GET setup/dictionary/socialnetworks
# Note: getListsOfsocialNetworks throws 400 if the socialnetworks
# module is disabled by setup
GET http://{{hostnport}}/api/index.php/setup/dictionary/socialnetworks
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].rowid" exists
jsonpath "$[*].code" exists
jsonpath "$[*].label" exists
jsonpath "$[*].url" exists
jsonpath "$[*].icon" exists

# GET sorted setup/dictionary/socialnetworks ASC
GET http://{{hostnport}}/api/index.php/setup/dictionary/socialnetworks?sortfield=rowid&sortorder=ASC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET reverse sorted setup/dictionary/socialnetworks DESC
GET http://{{hostnport}}/api/index.php/setup/dictionary/socialnetworks?sortfield=rowid&sortorder=DESC
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[0].code" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/socialnetworks?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with active=0
GET http://{{hostnport}}/api/index.php/setup/dictionary/socialnetworks?active=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/socialnetworks?sqlfilters=invalidfilter
HTTP 400

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/socialnetworks
{}
HTTP 405

# PUT - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/dictionary/socialnetworks
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/socialnetworks
HTTP 405
