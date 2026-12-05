# GET setup/dictionary/shipping_methods
# Note: getShippingModes has no sortfield/sortorder parameters -
# the ORDER BY is commented out in the implementation
GET http://{{hostnport}}/api/index.php/setup/dictionary/shipping_methods
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$[*].id" exists
jsonpath "$[*].code" exists
jsonpath "$[*].label" exists
jsonpath "$[*].tracking" exists

# GET with limit and page
GET http://{{hostnport}}/api/index.php/setup/dictionary/shipping_methods?limit=1&page=0
HTTP 200
[Asserts]
jsonpath "$" isList
jsonpath "$" count == 1

# GET with active=0
GET http://{{hostnport}}/api/index.php/setup/dictionary/shipping_methods?active=0
HTTP 200
[Asserts]
jsonpath "$" isList

# GET with invalid sqlfilters
GET http://{{hostnport}}/api/index.php/setup/dictionary/shipping_methods?sqlfilters=invalidfilter
HTTP 400

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/dictionary/shipping_methods
{}
HTTP 405

# PUT - method not allowed, endpoint only supports GET
PUT http://{{hostnport}}/api/index.php/setup/dictionary/shipping_methods
{}
HTTP 405

# DELETE - method not allowed, endpoint only supports GET
DELETE http://{{hostnport}}/api/index.php/setup/dictionary/shipping_methods
HTTP 405
