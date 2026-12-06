# Module prerequisite check: commande (and societe) must be enabled
GET http://{{hostnport}}/api/index.php/setup/modules
HTTP 200
[Asserts]
jsonpath "$.commande" exists
jsonpath "$.societe" exists

# GET orders
GET http://{{hostnport}}/api/index.php/orders
HTTP 200

# GET sorted orders
GET http://{{hostnport}}/api/index.php/orders?sortfield=t.rowid&sortorder=ASC
HTTP 200

# GET sorted orders
GET http://{{hostnport}}/api/index.php/orders?sortfield=t.rowid&sortorder=DESC
HTTP 200

# GET with limit and page
GET http://{{hostnport}}/api/index.php/orders?limit=100&page=1
HTTP 200

# GET with thirdparty_ids
GET http://{{hostnport}}/api/index.php/orders?thirdparty_ids=1
HTTP 200

# GET with properties
GET http://{{hostnport}}/api/index.php/orders?properties=id%2Cstatus
HTTP 200

# GET with valid sqlfilters
GET http://{{hostnport}}/api/index.php/orders?sqlfilters=(t.rowid:>=:1)
HTTP 200

# GET with syntactically invalid sqlfilters
GET http://{{hostnport}}/api/index.php/orders?sqlfilters=invalid_syntax
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "Error when validating parameter sqlfilters"

# GET with sqlfilters on unknown column - see issue #43984
GET http://{{hostnport}}/api/index.php/orders?sqlfilters=(t.nonexistent_column:>=:1)
HTTP 503
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 503

# GET with count=1
GET http://{{hostnport}}/api/index.php/orders?count=1
HTTP 200
[Asserts]
jsonpath "$.count" >= 0

# GET with pagination_data=false
GET http://{{hostnport}}/api/index.php/orders?pagination_data=false
HTTP 200

# GET with pagination_data=true
GET http://{{hostnport}}/api/index.php/orders?pagination_data=true
HTTP 200
[Asserts]
jsonpath "$.data" exists
jsonpath "$.pagination.total" >= 0
jsonpath "$.pagination.page" >= 0
jsonpath "$.pagination.page_count" >= 0
jsonpath "$.pagination.limit" == 100

# GET order with ID 0 - returns a specimen record (runtime: 200, unlike proposals/tax)
GET http://{{hostnport}}/api/index.php/orders/0
HTTP 200
[Asserts]
jsonpath "$.ref" == "SPECIMEN"
jsonpath "$.specimen" == 1
jsonpath "$.lines" exists

# GET specimen with contact_list=-1
GET http://{{hostnport}}/api/index.php/orders/0?contact_list=-1
HTTP 200
[Asserts]
jsonpath "$.ref" == "SPECIMEN"

# GET non-existing order by id
GET http://{{hostnport}}/api/index.php/orders/99999999
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Order not found"

# GET non-existing order by ref
GET http://{{hostnport}}/api/index.php/orders/ref/nonexistent_ref_99999999
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404

# GET non-existing order by ref_ext
GET http://{{hostnport}}/api/index.php/orders/ref_ext/nonexistent_refext_99999999
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404

# GET orders DOLAPIENTITY: 1
GET http://{{hostnport}}/api/index.php/orders
DOLAPIENTITY: 1
HTTP 200

# GET orders DOLAPIENTITY: 2 (runtime vinder over klasse-source; juster ved fejl)
GET http://{{hostnport}}/api/index.php/orders
DOLAPIENTITY: 2
HTTP 403
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 403

# Capture an existing order ID for positive GET tests
GET http://{{hostnport}}/api/index.php/orders?limit=1
HTTP 200
[Captures]
order_id: jsonpath "$[0]['id']"

# GET existing order by captured id
GET http://{{hostnport}}/api/index.php/orders/{{ order_id }}
HTTP 200
[Asserts]
jsonpath "$.id" == {{ order_id }}

# GET lines of an existing order
GET http://{{hostnport}}/api/index.php/orders/{{ order_id }}/lines
HTTP 200

# GET single non-existing line of an existing order
GET http://{{hostnport}}/api/index.php/orders/{{ order_id }}/lines/99999999
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Line not found"

# GET contacts of an existing order
GET http://{{hostnport}}/api/index.php/orders/{{ order_id }}/contacts
HTTP 200

# GET specimen contacts (id 0)
GET http://{{hostnport}}/api/index.php/orders/0/contacts
HTTP 200

# GET shipments of an existing order (usually none -> 404 per Swagger probe)
GET http://{{hostnport}}/api/index.php/orders/{{ order_id }}/shipment
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
