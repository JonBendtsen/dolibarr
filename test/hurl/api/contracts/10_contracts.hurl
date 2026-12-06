# Contracts API - GET-only tests (POST/PUT/DELETE coverage belongs in 30_/50_/70_ files)

# Module prerequisite check: contrat and societe must be enabled
GET http://{{hostnport}}/api/index.php/setup/modules
HTTP 200
[Asserts]
jsonpath "$.contrat" exists
jsonpath "$.societe" exists

# GET contracts
GET http://{{hostnport}}/api/index.php/contracts
HTTP 200

# GET sorted contracts ASC
GET http://{{hostnport}}/api/index.php/contracts?sortfield=t.rowid&sortorder=ASC
HTTP 200

# GET sorted contracts DESC
GET http://{{hostnport}}/api/index.php/contracts?sortfield=t.rowid&sortorder=DESC
HTTP 200

# GET with limit and page
GET http://{{hostnport}}/api/index.php/contracts?limit=100&page=1
HTTP 200

# GET with thirdparty_ids
GET http://{{hostnport}}/api/index.php/contracts?thirdparty_ids=1
HTTP 200

# GET with properties
GET http://{{hostnport}}/api/index.php/contracts?properties=id%2Cstatus
HTTP 200

# GET with sqlfilters (valid) - see issue #43984 for the 503 on unknown columns
GET http://{{hostnport}}/api/index.php/contracts?sqlfilters=(t.ref%3Alike%3A'SPECIMEN%25')
HTTP 200

# GET with sqlfilters (syntactically invalid) -> 400
GET http://{{hostnport}}/api/index.php/contracts?sqlfilters=(t.ref%3Alike%3A'SPECIMEN%25'%20and%20(t.rowid%3A%3E%3A0)
HTTP 400
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 400
jsonpath "$.error.message" contains "Error when validating parameter sqlfilters"

# GET with sqlfilters (unknown column) -> 503 (syntax is valid, column does not exist)
GET http://{{hostnport}}/api/index.php/contracts?sqlfilters=(t.nosuchcolumn%3A%3D%3A1)
HTTP 503
[Asserts]
jsonpath "$.error" exists

# GET with count=1
GET http://{{hostnport}}/api/index.php/contracts?count=1
HTTP 200
[Asserts]
jsonpath "$.count" >= 0

# GET with pagination_data=false
GET http://{{hostnport}}/api/index.php/contracts?pagination_data=false
HTTP 200

# GET with pagination_data=true
GET http://{{hostnport}}/api/index.php/contracts?pagination_data=true
HTTP 200
[Asserts]
jsonpath "$.data" exists
jsonpath "$.pagination.total" >= 0
jsonpath "$.pagination.page" >= 0
jsonpath "$.pagination.page_count" >= 0
jsonpath "$.pagination.limit" == 100

# GET with withLines=false
GET http://{{hostnport}}/api/index.php/contracts?withLines=false
HTTP 200

# GET contract with ID 0 -> specimen record (runtime: 200, unlike proposals' 400)
GET http://{{hostnport}}/api/index.php/contracts/0
HTTP 200
[Asserts]
jsonpath "$.id" == 0
jsonpath "$.ref" == "SPECIMEN"
jsonpath "$.specimen" == 1
jsonpath "$.lines" exists

# GET contract with ID 0 and withLines=false
GET http://{{hostnport}}/api/index.php/contracts/0?withLines=false
HTTP 200
[Asserts]
jsonpath "$.id" == 0
jsonpath "$.lines" not exists

# GET contract with ID 0 and properties filter
GET http://{{hostnport}}/api/index.php/contracts/0?properties=id%2Cref
HTTP 200
[Asserts]
jsonpath "$.id" == 0
jsonpath "$.ref" == "SPECIMEN"

# GET lines of contract with ID 0 -> 404 (specimen is not persisted, fetch fails)
GET http://{{hostnport}}/api/index.php/contracts/0/lines?sortfield=d.rowid&sortorder=ASC&limit=100
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Contract not found"

# GET a contract with a non-existing id -> 404
GET http://{{hostnport}}/api/index.php/contracts/99999999
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Contract not found"

# GET lines of a contract with a non-existing id -> 404
GET http://{{hostnport}}/api/index.php/contracts/99999999/lines
HTTP 404
[Asserts]
jsonpath "$.error" exists
jsonpath "$.error.code" == 404
jsonpath "$.error.message" contains "Contract not found"

# Positive-ID tests: require at least one contract in the database.
# Uncomment this block when the target Dolibarr has contracts (this file is
# GET-only and must not create test data).
#
# GET http://{{hostnport}}/api/index.php/contracts?limit=1
# HTTP 200
# [Captures]
# contract_id: jsonpath "$[0].id"
#
# GET http://{{hostnport}}/api/index.php/contracts/{{ contract_id }}
# HTTP 200
# [Asserts]
# jsonpath "$.id" == {{ contract_id }}
#
# GET http://{{hostnport}}/api/index.php/contracts/{{ contract_id }}/lines?sortfield=d.rowid&sortorder=ASC&limit=100
# HTTP 200
#
# GET http://{{hostnport}}/api/index.php/contracts/{{ contract_id }}/lines?sqlfilters=(d.qty%3A%3E%3A0)
# HTTP 200
#
# GET http://{{hostnport}}/api/index.php/contracts/{{ contract_id }}/lines?pagination_data=true
# HTTP 200

# GET contracts DOLAPIENTITY: 1
GET http://{{hostnport}}/api/index.php/contracts
DOLAPIENTITY: 1
HTTP 200
