# GET setup/establishments - list (may be empty if HRM module has no establishments)
GET http://{{hostnport}}/api/index.php/setup/establishments
HTTP 200
[Asserts]
jsonpath "$" isList

# GET setup/establishments/0 - id below minimum
GET http://{{hostnport}}/api/index.php/setup/establishments/0
HTTP 404
{"error":{"code":404,"message":"Not Found: Establishment not found"}}

# GET setup/establishments with unknown big id
GET http://{{hostnport}}/api/index.php/setup/establishments/99999999
HTTP 404
{"error":{"code":404,"message":"Not Found: Establishment not found"}}

# GET setup/establishments with empty id in path - trailing slash
# resolves to the list route, same behaviour as the plain list call
GET http://{{hostnport}}/api/index.php/setup/establishments/
HTTP 200
[Asserts]
jsonpath "$" isList

# POST - method not allowed, endpoint only supports GET
POST http://{{hostnport}}/api/index.php/setup/establishments
{}
HTTP 405

# PUT - route establishments/{id} matches but no PUT handler exists
PUT http://{{hostnport}}/api/index.php/setup/establishments/0
{}
HTTP 404

# DELETE - route establishments/{id} matches but no DELETE handler exists
DELETE http://{{hostnport}}/api/index.php/setup/establishments/0
HTTP 404
