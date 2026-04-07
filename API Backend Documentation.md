# **Tài liệu sử dụng API của hệ thống**

1. ## *Tổng quan*

2. ## *APIs Quản lý tài khoản và xác thực*

3. ## *APIs Đánh giá*

4. ## *APIs Bảng điều khiển (Dashboard) & Phân tích*

5. ## *Quản lý và Cấu hình*

   

## **1\. Tổng quan**

* IP: [113.160.225.173:8005](http://113.160.225.173:8005)

* IP Swagger UI API Documentation: [113.160.225.173:8005/docs](http://113.160.225.173:8005/docs)

* Base URL: theo domain deploy của backend, tất cả endpoint bên dưới là đường dẫn tương đối bắt đầu từ /api/...

* Authentication: JWT Bearer token là cơ chế mặc định của toàn bộ hệ thống

* Permission mặc định: IsAuthenticated

* Thời hạn hiệu lực của access token: 1 ngày

* Thời hạn hiệu lực refresh token: 7 ngày

* Headers thường dùng

  * Authorization: Bearer \<access\_token\>

  * Content-Type: application/json


**Ghi chú: Format response thường gặp:**

* Envelope chuẩn của Django REST Framework \+ BusinessException:

| {  "success": false,  "data": null,  "message": "Human-readable error message",  "errors": {    "field\_name": \[      "Validation detail"    \]  } } |
| :---- |

Envelope riêng của nhóm Evaluation

| {  "message": "Single domain evaluation accepted.",  "data": {    "results": \[\]  }} |
| :---- |

Error riêng của nhóm Evaluation:

| {  "error": "rate\_limit\_exceeded",  "message": "Rate limit exceeded for agent evaluation. Limit today is 2.",  "data": {    "eval\_type": "agent",    "resets\_in\_seconds": 3600  }} |
| :---- |

API upload file dùng multipart/form-data

* Một số API public sẽ ghi rõ AllowAny


## **2\. APIs Quản lý tài khoản và xác thực**

### **2.1 Đăng ký tài khoản**

* **Endpoint:** POST /api/register/

* **Mô tả:** Tạo tài khoản mới, account được tạo ở trạng thái chưa active và hệ thống gửi email xác thực

* **Authentication:** Không cần token

 

 Request

* **Headers:** Content-Type: application/json

* **Body (JSON):**

| {  "username": "string \- tên đăng nhập",  "password": "string \- mật khẩu",  "email": "string \- email duy nhất",  "first\_name": "string \- optional",  "last\_name": "string \- optional"  } |
| :---- |

 Response

* **Success (201)**

 

| {   "message": "Đăng ký thành công\! Vui lòng kiểm tra email để kích hoạt." } |
| :---- |

         

 

* **Error (400)**

 

| {   "success": false,   "data": null,   "message": "Email này đã tồn tại trên hệ thống.",   "errors": {     "email": \[       "Email này đã tồn tại trên hệ thống."     \]   } } |
| :---- |

Logic

* User mới được tạo với is\_active \= false

* Hệ thống gửi email verify ngay sau khi đăng ký

 

### **2.2 Đăng nhập**

* **Endpoint:** POST /api/login/

* **Mô tả:** Đăng nhập vào hệ thống để sử dụng các API đánh giá 

* **Authentication:** Lấy cặp JWT token theo flow mặc định của SimpleJWT

 

Request

* **Headers:** Content-Type: application/json

* **Body (JSON):**

 

| {   "username": "string",   "password": "string" } |
| :---- |

         

 

Response

* **Success (200)**

| {   "refresh": "jwt refresh token",   "access": "jwt access token" } |
| :---- |

* **Error (401)**

| {   "detail": "No active account found with the given credentials" } |
| :---- |

Logic

* Endpoint này dùng TokenObtainPairView của SimpleJWT

* Response thực tế theo behavior mặc định của SimpleJWT

 

### **2.3 Làm mới mã truy cập (access token)** 

* **Endpoint:** POST /api/token/refresh/

* **Mô tả:** Lấy access token mới từ refresh token

* **Authentication:** Không cần khi access token đang còn hiệu lực

 

 Request

* **Headers:** Content-Type: application/json

* **Body (JSON):**

| {   "refresh": "jwt refresh token" } |
| :---- |

 

Response

* **Success (200)**

| {   "access": "new access token" } |
| :---- |

* **Error (401)**

 

| {   "detail": "Token is invalid or expired",   "code": "token\_not\_valid" } |
| :---- |

Logic

* Endpoint này dùng TokenRefreshView mặc định của SimpleJWT

 

### **2.4 Đăng xuất**

* **Endpoint:** POST /api/logout/

* **Mô tả:** Blacklist refresh token để refresh token đó không dùng lại được nữa

* **Authentication:** Cần Bearer access token

 

 Request

* **Headers:**

  * Authorization: Bearer \<access\_token\>

  * Content-Type: application/json

* **Body (JSON):**

| {   "refresh": "jwt refresh token" } |
| :---- |

Response

* **Success (205)**

| {   "detail": "Đăng xuất thành công\!" } |
| :---- |

       

* **Error (400)**

| {   "error": "Refresh token is required." } |
| :---- |

* **Error (400)**

 

| {   "success": false,   "data": null,   "message": "Token không hợp lệ\!",   "errors": null } |
| :---- |

Logic

* Phải gửi refresh trong body

* Theo code hiện tại, logout chỉ blacklist refresh, không revoke access token đang cầm trên client

 

### **2.5 Xác thực email**

* **Endpoint:** GET /api/auth/verify/{uidb64}/{token}/

* **Mô tả:** Kích hoạt tài khoản qua link xác thực email

* **Authentication:** Không cần token

Request

* **Path params:**

  * uidb64: user id được mã hóa base64

  * token: token verify do backend tạo

 

Response

* **Success (200)**

| {   "message": "Tài khoản đã được kích hoạt\!" } |
| :---- |

* **Error (400)**

| {   "success": false,   "data": null,   "message": "Link xác nhận không hợp lệ hoặc đã hết hạn.",   "errors": null } |
| :---- |

### **2.6 Tạo tài khoản nhân viên nội bộ**

* **Endpoint:** POST /api/internal/auth/staff/

* **Mô tả:** Tạo tài khoản staff mới

* **Authentication:** Cần Bearer access token

* **Authorization:** User gọi API phải là superuser ( is\_superuser \= true )

Request

* **Headers:**

  * Authorization: Bearer \<access\_token\>

  * Content-Type: application/json

* **Body (JSON):**

|    {           "username": "string",            "password": "string",           "email": "string",           "first\_name": "string \- optional",           "last\_name": "string \- optional"         }     |
| :---- |

Response

* **Success (201)**

|  {           "message": "Tạo tài khoản staff thành công. Vui lòng yêu cầu người dùng xác thực email.",           "data": {             "id": 12,             "username": "staff01",             "email": "staff01@example.com",             "is\_staff": true,             "is\_superuser": false,             "is\_active": false           }         }     |
| :---- |

* **Error (403)**

|    {           "success": false,           "data": null,           "message": "Bạn không có quyền tạo tài khoản staff.",           "errors": null         }   |
| :---- |

## **3\. APIs Đánh giá**

### **3.1  Đánh giá từng tên miền**

* **Endpoint:** POST /api/evaluation/evaluate/single/

* **Mô tả:** Gửi 1 domain/url để hệ thống đánh giá

* **Authentication:** Cần Bearer access token 

Request

* **Headers:**

  * Authorization: Bearer \<access\_token\>

  * Content-Type: application/json

* **Body (JSON):**

|    {           "domain": "example.com hoặc \<https://example.com\>"      }     |
| :---- |

Response

* **Success (202)**

|   {           "message": "Single domain evaluation accepted.",           "data": {             "results": \[               {                 "domain": "example.com",                 "status": "processing",                 "job\_id": "1::uuid",                 "message": "Domain queued for evaluation."               }             \]           }         }    |
| :---- |

* **Success (202) nếu tên miền đó có trong cache rồi sẽ trả về kết quả:**

| {   "message": "Single domain evaluation accepted.",   "data": {     "results": \[       {         "domain": "fabet.com",         "status": "completed",         "result": 1,         "source": "cache",         "data": {           "domain": "fabet.com",           "entropy": 2.322,           "percentageDigits": 0,           "domainLength": 5,           "specialChars": 0,           "TLD": false,           "passiveDNSLen": 2,           "uniqueAddresses": 2,           "uniqueHostnames": 2,           "asnSwitch": 1,           "ipCount": 12,           "subdomainDepth": 0,           "ttlValue": 297,           "typeId": 2,           "typeDomain": "Cờ bạc",           "flagSegment": "Fabet \- Trang Cá Độ Cá Cược Bóng Đá .....",           "officialDomain": "fabet",           "note": "Stage II label=1, Model V1 label=1",           "lastUpdate": "30/03/2026",           "result": 1,           "modelUsed": "v2\_multitask\_segment\_hf",           "isActive": 1,           "result\_recheck": 1,           "probabilities\_recheck": \[             0.3831046223640442,             0.6168954372406006           \],           "note\_recheck": "Kiểm tra lại với đặc trưng và tên miền",           "matchedKeywords": \[         {           "keyword": "trung ương",           "category": "Từ khóa chính trị \- tổ chức Đảng",           "violation\_level": 0         },         {           "keyword": "tô lâm",           "category": "Tên lãnh đạo đảng và nhà nước",           "violation\_level": 0         },         {           "keyword": "lãnh đạo",           "category": "Từ khóa chính trị \- tổ chức Đảng",           "violation\_level": 0         }       }     \]   } } |
| :---- |

* **Error (400)**

|   {           "error": "invalid\_eval\_type",           "message": "Invalid eval\_type. Must be 'normal' or 'agent'.",           "data": {}         }     |
| :---- |

* **Error (429)**

Nếu người dùng không đăng nhập với vai trò *staff*  hay *superadmin* thì sẽ bị lỗi nếu như sử dụng quá lượt cho phép.

Với người dùng là *staff*  hay *superadmin*  thì sẽ không bị giới hạn ở đánh giá tên miền

|   {           "error": "rate\_limit\_exceeded",           "message": "Rate limit exceeded for normal evaluation. Limit today is 100.",           "data": {             "eval\_type": "agent",             "resets\_in\_seconds": 3600           }         }    |
| :---- |

Logic

* Có thể trả về trạng thái processing, completed, hoặc error tùy cache/whitelist/queue

* Nếu domain đang được xử lý, quota sẽ được rollback lại

### **3.2 Truy vấn kết quả đánh giá từng tên miền**

* **Endpoint:** GET /api/evaluation/evaluate/single/{job\_id}/

* **Mô tả:** Lấy trạng thái xử lý của một lần đánh giá từng tên miền

* **Authentication:** Cần Bearer access token

 Request

* **Headers:** Authorization: Bearer \<access\_token\>

* **Path params:**

  * job\_id: ID job trả về từ API đánh giá đơn

 

Response

* **Success (200)**

|     {           "message": "Evaluation job status fetched successfully.",           "data": {             "job\_id": "1::uuid",             "domain": "example.com",             "status": "processing",             "message": "Domain queued for evaluation."           }         }     |
| :---- |

* **Success khi hoàn tất (200)**

|  {   "message": "Evaluation job status fetched successfully.",   "data": {     "job\_id": "1::ee2a19c9-7361-458b-a3e8-6c019432e5be",     "domain": "fabet.bot",     "status": "completed",     "evaluation": {       "domain": "fabet.bot",       "entropy": 2.322,       "percentageDigits": 0,       "domainLength": 5,       "specialChars": 0,       "TLD": false,       "passiveDNSLen": 2,       "uniqueAddresses": 2,       "uniqueHostnames": 2,       "asnSwitch": 1,       "ipCount": 12,       "subdomainDepth": 0,       "ttlValue": 298,       "typeId": 2,       "typeDomain": "Cờ bạc",       "flagSegment": "Fabet \- Trang Cá Độ Cá Cược Bóng Đá...",       "officialDomain": "fabet",       "note": "Stage II label=1, Model V1 label=1",       "lastUpdate": "30/03/2026",       "result": 1,       "modelUsed": "v2\_multitask\_segment\_hf",       "isActive": 1,       "result\_recheck": 1,       "probabilities\_recheck": \[         0.10638134181499481,         0.893618643283844       \],       "note\_recheck": "Kiểm tra lại với đặc trưng và tên miền",       "matchedKeywords": \[         {           "keyword": "trung ương",           "category": "Từ khóa chính trị \- tổ chức Đảng",           "violation\_level": 0         },         {           "keyword": "tô lâm",           "category": "Tên lãnh đạo đảng và nhà nước",           "violation\_level": 0         },         {           "keyword": "lãnh đạo",           "category": "Từ khóa chính trị \- tổ chức Đảng",           "violation\_level": 0     }   } }  |
| :---- |

* **Error (404)**

|     {           "success": false,           "data": null,           "message": "Job not found.",           "errors": {             "detail": "Job not found."           }         }     |
| :---- |

### **3.3 Đánh giá danh sách tên miền thông qua files**

* **Endpoint:** POST /api/evaluation/evaluate/batch/

* **Mô tả:** Upload file chứa nhiều domain/url để đánh giá hàng loạt

* **Authentication:** Cần Bearer access token

 

Request

* **Headers:**

  * Authorization: Bearer \<access\_token\>

  * Content-Type: multipart/form-data

* **Form-data:**

  * file: file .txt, .csv, .xlsx, .xls, file chứa tối đa 10.000 tên miền 

 

Response

* **Success (202)**

|     {           "message": "Batch evaluation accepted.",           "data": {             "batch\_id": "uuid",             "details": {}           }         }    |
| :---- |

* **Success nếu file đã submit trước đó (202)**

|     {           "message": "Batch evaluation accepted.",           "data": {             "batch\_id": "uuid",             "details": {}           }         }     |
| :---- |

* **Error (400) nếu người dùng nhập file không đúng định dạng sẽ gặp lỗi**

|     {           "success": false,           "data": null,           "message": "Unsupported file type. Allowed: .txt, .csv, .xlsx, .xls",           "errors": {             "file": \[               "Unsupported file type. Allowed: .txt, .csv, .xlsx, .xls"             \]           }         }          |
| :---- |

 

* **Error (429)**

Nếu người dùng không đăng nhập với vai trò *staff*  hay *superadmin* thì sẽ bị lỗi nếu như sử dụng quá lượt cho phép.

Với người dùng là *staff*  hay *superadmin*  thì sẽ không bị giới hạn ở đánh giá tên miền

|    {           "error": "rate\_limit\_exceeded",           "message": "Rate limit exceeded for normal evaluation. Limit today is 100.",           "data": {             "eval\_type": "normal",             "resets\_in\_seconds": 3600           }         }     |
| :---- |

Logic

* File Excel/CSV phải có cột tên domain, url hoặc tên miền

* Hệ thống tự deduplicate domain trước khi tính quota

* Batch được xử lý async và frontend phải poll qua batch\_id

 

### **3.4 Truy vấn kết quả từ đánh giá danh sách tên miền** 

* **Endpoint:** GET /api/evaluation/evaluate/batch/{batch\_id}/

* **Mô tả:** Lấy tiến độ và kết quả của batch

* **Authentication:** Cần Bearer access token

 

Request

* **Headers:** Authorization: Bearer \<access\_token\>

* **Path params:**

  * batch\_id: UUID batch

 

Response

* **Success (200)**

|     {           "message": "Batch evaluation status fetched successfully.",           "data": {             "batch\_id": "uuid",             "status": "processing",             "total": 10,             "processed": 4,             "completed": 3,             "failed": 1,             "progress\_percent": 40.0,             "results": {               "example.com": {                 "result": 1,                 "modelUsed": "hybrid\_v1"               }             }           }         }   |
| :---- |

* **Error (400) Nếu batch\_id không đúng sẽ có kết quả lỗi**

| {   "success": false,   "data": null,   "message": "Batch not found.",   "errors": {     "detail": "Batch not found."   } } |
| :---- |

### **3.5 Phân tích website bằng tác nhân AI** 

* **Endpoint:** POST /api/evaluation/evaluate/agent-analyze/

* **Mô tả:** Gửi một URL sang Agent service để phân tích sâu nội dung website

* **Authentication:** Cần Bearer access token 

**\* Request:** 

* **Headers:**

  * Authorization: Bearer \<access\_token\>

  * Content-Type: application/json

* **Body (JSON):**

|   {           "url": "example.com"     }     |
| :---- |

Response

* **Success (202)** 

|     {           "status": "processing",           "message": "Task queued for agent analysis.",           "job\_id": "uuid"         }  |
| :---- |

* **Error (429)**

|     {           "error": "rate\_limit\_exceeded",           "message": "Rate limit exceeded for agent evaluation. Limit today is 20.",           "eval\_type": "agent",           "resets\_in\_seconds": 3600         }     |
| :---- |

* **Error (500)**

|     {           "error": "Failed to enqueue task"         }     |
| :---- |

Logic

* API này luôn dùng quota agent

* Trả về job\_id để frontend poll trạng thái phân tích sâu

 

### **3.6 Truy vấn kết quả phân tích từ tác nhân AI**

* **Endpoint:** GET /api/evaluation/evaluate/agent-analyze/{job\_id}/

* **Mô tả:** Lấy kết quả agent analysis theo job\_id

* **Authentication:** Cần Bearer access token

 

Request

* **Headers:** Authorization: Bearer \<access\_token\>

* **Path params:**

  * job\_id: UUID job agent

 

Response

* **Success (200) khi đang xử lý**

|    {           "status": "processing",           "message": "No result found yet or queued in background."         }     |
| :---- |

* **Success (200) khi hoàn tất**

| {   "status": "completed",   "error\_message": null,   "label": "0",   "content\_report": {     "type": "Content",     "attribute": \[       "text"     \],     "analysis": "The website is a legitimate and licensed major news portal in Vietnam (VietNamNet)...",     "evidence": \[       "License information clearly stated: 146/GP-BVHTTDL, issued on 17/10/2025.",     \],     "score": 10   },   "web\_screenshot": “mã base64”   "image\_report": {     "type": "Screenshot",     "attribute": \[       "base64"     \],     "analysis": "The screenshot displays the interface of VietNamNet...",     "evidence": \[       "Official 'VietNamNet' logo and professional header design.",     \],     "score": 10   },   "full\_report": {     "result": 0,     "analyst": "The website is identified as VietNamNet..."   },   "updated\_at": "2026-03-31T00:58:26.714319Z" }  |
| :---- |

* **Error (404)**

|     {           "error": "Job ID not found or expired"         }     |
| :---- |

 

### **3.7 Kiểm tra hạn mức sử dụng** 

* **Endpoint:** GET /api/evaluation/quota/

* **Mô tả:** Trả về quota daily hiện tại của user

* **Authentication:** Cần Bearer access token

 

Request

* **Headers:** Authorization: Bearer \<access\_token\>

 

Response

* **Success (200)**

|     {           "normal": {             "used": 12,             "limit": 100,             "remaining": 88           },           "agent": {             "used": 1,             "limit": 2,             "remaining": 1           },           "resets\_in\_seconds": 3600         }     |
| :---- |

Logic

* Với staff/superuser, normal.limit có thể là null và remaining cũng là null

* API này trả raw JSON, không bọc trong message/data

### **3.8 Đánh giá từng tên miền và post vào webhook**

* **Endpoint:** GET /api/evaluation/evaluate/single/webhook/

* **Mô tả:** Gửi 1 domain/url để hệ thống đánh giá, sau khi đánh giá xong thì đẩy vào webhook url. Webhook url và secret key được config trước.

* **Authentication:** Cần Bearer access token

 

Request

* **Headers:** 

  * Authorization: Bearer \<access\_token\>

  * Content-Type: application/json

* **Body (JSON):**

|    {           "domain": "example.com hoặc \<https://example.com\>"      }     |
| :---- |

 

Response

* **Success (200)**

|    {        "status": "accepted",        "message": "Yêu cầu đã được tiếp nhận. Kết quả sẽ được gửi đến webhook khi hoàn tất",        "data": {          "results": \[            {              "domain": "example.com",              "status": "processing",              "job\_id": "user\_id::uuid",             "message": "Domain queued for evaluation."           }         \]       }     } |
| :---- |

**Callback (System \-\> Client Webhook)**

  Khi quá trình đánh giá hoàn tất, hệ thống sẽ POST dữ liệu sau đến URL webhook 

* **Headers:**

   **\- X-Webhook-Secret: \<secret\_key\> (nếu có cấu hình)**

* **Body (JSON):**

| {   "job\_id": "1::a1ac47e9-d3f3-463d-ad4d-e323f456bbc7",   "domain": "nhathuoclongchau.com.vn",   "status": "completed",   "evaluation": {     "domain": "nhathuoclongchau.com.vn",     "entropy": 3.078,     "percentageDigits": 0,     "domainLength": 16,     "specialChars": 0,     "TLD": false,     "passiveDNSLen": 2,     "uniqueAddresses": 2,     "uniqueHostnames": 2,     "asnSwitch": 1,     "ipCount": 6,     "subdomainDepth": 0,     "ttlValue": 298,     "typeId": 6,     "typeDomain": "E-commerce",     "flagSegment": "",     "officialDomain": "nhathuoclongchau",     "note": "Không phát hiện độc hại",     "lastUpdate": "31/03/2026",     "result": 0,     "modelUsed": "v2\_multitask\_segment\_hf",     "isActive": 1,     "result\_recheck": \-1,     "probabilities\_recheck": \[       0,       100     \],     "note\_recheck": "Label=0 sau khi kiểm tra filters, không cần recheck với Model V1",     "matchedKeywords": \[\]   } } |
| :---- |

### 

### **3.9 Đánh giá danh sách tên miền thông qua files và post vào webhook**

* **Endpoint:** POST /api/evaluation/evaluate/batch/webhook/

* **Mô tả:** Upload file chứa nhiều domain/url để đánh giá hàng loạt. Hệ thống sẽ xử lý và gửi tổng hợp kết quả về webhook khi toàn bộ tệp được quét xong.

* **Authentication:** Cần Bearer access token

 Request

* **Headers:**

  * Authorization: Bearer \<access\_token\>

  * Content-Type: multipart/form-data

* **Form-data:**

  * file: file .txt, .csv, .xlsx, .xls, file chứa tối đa 10.000 tên miền 

Response

* **Success (202)**

|  {       "status": "accepted",       "message": "Yêu cầu đã được tiếp nhận. Kết quả sẽ được gửi đến webhook khi hoàn tất",       "batch\_id": "batch\_uuid"     } |
| :---- |

**Callback (System \-\> Client Webhook)**

* **Headers:**

   **\- X-Webhook-Secret: \<secret\_key\> (nếu có cấu hình)**

* **Body (JSON):**

| {   "batch\_id": "e674bc4c-6cd2-4bf5-b338-051aa8fbf222",   "status": "completed",   "total": 10,   "completed": 10,   "failed": 0,   "results": {     "dienmayxanh.com": {       "domain": "dienmayxanh.com",       "entropy": 3.096,       "percentageDigits": 0,       "domainLength": 11,       "specialChars": 0,       "TLD": false,       "passiveDNSLen": 1,       "uniqueAddresses": 1,       "uniqueHostnames": 1,       "asnSwitch": 1,       "ipCount": 3,       "subdomainDepth": 0,       "ttlValue": 7198,       "typeId": 6,       "typeDomain": "E-commerce",       "flagSegment": "",       "officialDomain": "dienmayxanh",       "note": "Không phát hiện độc hại",       "lastUpdate": "31/03/2026",       "result": 0,       "modelUsed": "v2\_multitask\_segment\_hf",       "isActive": 1,       "result\_recheck": \-1,       "probabilities\_recheck": \[         0,         100       \],       "note\_recheck": "Label=0 sau khi kiểm tra filters, không cần recheck với Model V1",       "matchedKeywords": \[\]     },    "[domain2.com](http://domain2.com)": {......},    "[domain3.com](http://domain2.com)": {......}, ………………………… } |
| :---- |

Logic

* File Excel/CSV phải có cột tên domain, url hoặc tên miền

* Hệ thống tự deduplicate domain trước khi tính quota

### **3.10 Phân tích website bằng tác nhân AI và post vào webhook**

* **Endpoint:** POST /api/evaluation/evaluate/agent-analyze/webhook/

* **Mô tả:** Gửi một URL sang Agent service để phân tích sâu nội dung website

* **Authentication:** Cần Bearer access token

 

Request

* **Headers:**

  * Authorization: Bearer \<access\_token\>

  * Content-Type: application/json

* **Body (JSON):**

|   {           "url": "example.com"     }     |
| :---- |

Response

* **Success (202)**

|  {       "status": "accepted",       "message": "Yêu cầu đã được tiếp nhận. Kết quả sẽ được gửi đến webhook khi hoàn tất",       "batch\_id": "agent\_job\_uuid"     } |
| :---- |

**Callback (System \-\> Client Webhook)**

* **Headers:**

   **\- X-Webhook-Secret: \<secret\_key\> (nếu có cấu hình)**

* **Body (JSON):**

**Response**

| {   "job\_id": "6adb1f2a-1235-4690-ae4c-f107c23503a1",   "url": "https://nhathuoclongchau.com.vn",   "status": "completed",   "result": {     "label": 0,     "content\_report": {       "type": "Content",       "attribute": \[         "text"       \],       "analysis": "The website is the official online platform for FPT Long Châu Pharmacy",       "evidence": \[         "Official branding of 'Nhà thuốc FPT Long Châu' with a dedicated health consultation hotline (1800 6928).",       \],       "score": 10     },     "web\_screenshot": “mã base64”,     "image\_report": {       "type": "Screenshot",       "attribute": \[         "base64"       \],       "analysis": "The screenshot displays the official and legitimate interface of 'Nhà Thuốc Long Châu'",       "evidence": \[         "Official 'Nhà Thuốc Long Châu' and 'FPT Retail' logos.",            \],       "score": 10     },     "full\_report": {       "result": 0,       "analyst": "The website is the official and legitimate platform for FPT Long Châu Pharmacy..."     }   } } |
| :---- |

## **4\. APIs Bảng điều khiển (Dashboard) & Phân tích**

### **4.1 Thống kê trong bảng điều khiển** 

* **Endpoint:** GET /api/dashboard/stats/

* **Mô tả:** Lấy số liệu thống kê dashboard theo số ngày gần nhất

* **Authentication:** Cần Bearer access token

Request

* **Headers:** Authorization: Bearer \<access\_token\>

Response

* **Success (200)**

|   {           "period\_days": 7,           "total\_evaluated": 120,           "total\_violations": 34,           "violation\_ratio": "28.33%",           "by\_type": \[             {               "type\_\_name": "Phishing",               "count": 20             }           \]         }   |
| :---- |

 

### **4.2 Danh sách đánh giá cho bảng điều khiển** 

* **Endpoint:** GET /api/dashboard/evaluations/

* **Mô tả:** Lấy toàn bộ kết quả đánh giá cho dashboard

* **Authentication:** Cần Bearer access token

Response

* **Success (200)**

|     \[           {             "id": 100,             "domain\_name": "example.com",             "result": true,             "model\_used": "xgboost\_v2",             "is\_active": true,             "is\_review": false,             "type\_name": "Phishing",             "created\_at": "2026-03-30T10:00:00Z",             "last\_label": {               "label": "Malicious",               "note": "manual review",               "label\_by": "admin"             }           }         \]   |
| :---- |

### **4.3 Chi tiết đánh giá cho bảng điều khiển** 

* **Endpoint:** GET /api/dashboard/evaluations/{id}/

* **Mô tả:** Lấy chi tiết một kết quả đánh giá

* **Authentication:** Cần Bearer access token

 

Response

* **Success (200)**

|  {           "id": 100,           "domain\_name": "example.com",           "result": true,           "model\_used": "xgboost\_v2",           "is\_active": true,           "is\_review": false,           "type\_name": "Phishing",           "created\_at": "2026-03-30T10:00:00Z",           "last\_label": {             "label": "Malicious",             "note": "manual review",             "label\_by": "admin"           }         }     |
| :---- |

## **5\. Quản lý và Cấu hình**

### **5.1 Danh sách trắng (Whitelist)** 

* **Endpoint:** GET /api/dashboard/whitelist/

* **Mô tả:** Lấy toàn bộ whitelist

* **Authentication:** Cần Bearer access token

 

Response

* **Success (200)**

|     \[           {             "id": 1,             "domain": 10,             "domain\_name": "example.com",             "domain\_display": "example.com",             "organization": "Example Inc",             "source": "manual",             "note": "trusted",             "added\_by\_name": "admin",             "created\_at": "2026-03-30T10:00:00Z"           }         \]     |
| :---- |

 

### **5.2 Thêm 1 tên miền vào danh sách trắng** 

* **Endpoint:** POST /api/dashboard/whitelist/

* **Mô tả:** Thêm domain vào whitelist

* **Authentication:** Cần Bearer access token

 

Request

* **Headers:**

  * Authorization: Bearer \<access\_token\>

  * Content-Type: application/json

* **Body (JSON):**

 

| {           "domain\_name": "example.com",           "organization": "Example Inc",           "source": "manual",           "note": "trusted domain"     }   |
| :---- |

Response

**Success (201)**

| {           "id": 1,           "domain": 10,           "domain\_name": "example.com",           "domain\_display": "example.com",           "organization": "Example Inc",           "source": "manual",           "note": "trusted domain",           "added\_by\_name": "admin",           "created\_at": "2026-03-30T10:00:00Z"         }  |
| :---- |

 

### **5.3 Thêm tên miền vào danh sách trắng bằng cách upload file**

* **Endpoint:** POST /api/dashboard/whitelist/upload/

* **Mô tả:** Thêm nhiều domain vào whitelist

* **Authentication:** Cần Bearer access token

Request

* **Headers:**

  * Authorization: Bearer \<access\_token\>

  * Content-Type: multipart/form-data

* **Form data:**

Text CSV (.csv), or Excel (.xlsx/.xls) file. File có 4 cột. ‘domain\_name’, ‘organization’, ‘source’, ‘note’.

Bắt buộc có có cột chứa  'domain\_name'.

Cột ‘organization’, ‘source’, ‘note’ có thể null 

Response

**Success (201)**

| {              "message": "File processed successfully.",              "data": result } |
| :---- |

### **5.4 Chi tiết danh sách trắng** 

* **Endpoint:** GET /api/dashboard/whitelist/{id}/

* **Mô tả:** Lấy chi tiết một whitelist item

* **Authentication:** Cần Bearer access token

 

Response

* **Success (200)**

|    {           "id": 1,           "domain": 10,           "domain\_name": "example.com",           "domain\_display": "example.com",           "organization": "Example Inc",           "source": "manual",           "note": "trusted domain",           "added\_by\_name": "admin",           "created\_at": "2026-03-30T10:00:00Z"         }     |
| :---- |

* **Error (404)**

| {           "error": "Whitelist not found."     }     |
| :---- |

 

### **5.5 Xóa 1 tên miền trong danh sách trắng** 

* **Endpoint:** DELETE /api/dashboard/whitelist/{id}/

* **Mô tả:** Xóa whitelist item

* **Authentication:** Cần Bearer access token

 

Response

* **Success (204)**

 Body rỗng.

 

### **5.6 Danh sách phân loại (Types)** 

* **Endpoint:** GET /api/dashboard/types/

* **Mô tả:** Lấy toàn bộ các thể loại  hiện có 

* **Authentication:** Cần Bearer access token

Response

* **Success (200)**

|    \[           {             "id": 1,             "name": "Phishing",             "description": "..."           }         \]     |
| :---- |

### **5.7 Danh sách thể loại từ khóa**

* **Endpoint:** GET /api/dashboard/type-keywords/

* **Mô tả:** Lấy toàn bộ các thể loại  hiện có 

* **Authentication:** Cần Bearer access token

Response

* **Success (200)**

|   \[   {     "id": 8,     "name": "Y tế",     "description": "Tập từ khóa liên quan đến lĩnh vực y tế, bao gồm bệnh lý, điều trị, chăm sóc sức khỏe và hệ thống y tế.",     "created\_at": "2026-04-06T06:48:13.133601Z"   }, …… \]     |
| :---- |

### **5.8 Thêm mới thể loại từ khóa.**

* **Endpoint:** POST/api/dashboard/type-keywords/  
* **Authentication:** Bearer Access Token

**Request:**

* **Headers:**

  * Authorization: Bearer \<access\_token\>

  * Content-Type: application/json

* **Body**

| {   "name": "Cờ bạc",   "description": "Các từ khóa liên quan đến cá cược, casino trực tuyến." } |
| :---- |

### **5.9 Danh sách từ khóa** 

* **Endpoint:** GET /api/dashboard/keywords/

* **Mô tả:** Lấy toàn bộ từ khóa 

* **Authentication:** Cần Bearer access token

 

Response

* **Success (200)**

|   \[          {     "id": 689,     "type\_keyword": 8,     "type\_keyword\_display": "Y tế",     "keyword": "thực phẩm chức năng",     "description": "Từ khóa chung về y tế, thực phẩm chức năng",     "violation\_level": 0,     "created\_at": "2026-04-06T07:18:56.090991Z"   },     \]     |
| :---- |

 

### **5.10 Tạo từ khóa mới** 

* **Endpoint:** POST /api/dashboard/keywords/

* **Mô tả:** Tạo keyword mới, backend sẽ tự get\_or\_create type theo type\_name

* **Authentication:** Cần Bearer access token

 

Request

* **Headers:**

  * Authorization: Bearer \<access\_token\>

  * Content-Type: application/json

* **Body (JSON):** 

|   {   "type\_keyword\_id": 0,   "keyword": "string",   "description": "string",   "violation\_level": 2147483647 } |
| :---- |

Response

* **Success (201)**

| {   "id": 0,   "type\_keyword": 0,   "type\_keyword\_display": "string",   "keyword": "string",   "description": "string",   "violation\_level": 2147483647,   "created\_at": "2026-04-06T08:44:46.895Z" }          |
| :---- |

### **5.11 Tạo từ khóa mới bằng cách upload file**

* **Endpoint:** POST /api/dashboard/keywords/upload/

* **Mô tả:** Thêm nhiều domain vào whitelist

* **Authentication:** Cần Bearer access token

Request

* **Headers:**

  * Authorization: Bearer \<access\_token\>

  * Content-Type: multipart/form-data

* **Form data:**

Text CSV (.csv), or Excel (.xlsx/.xls) file. File có 4 cột. ‘keyword’, ‘organization’, ‘description’, ‘violation\_level’.

Bắt buộc có có cột chứa  'keyword'.

Còn lại có thể null

Response

**Success (201)**

| {              "message": "File processed successfully.",              "data": result } |
| :---- |

## **6\.  Mô tả kết quả trả về của các mô hình**

### **6.1 Các trường dữ liệu chung** 

| Trường | Kiểu | Ý nghĩa và Các giá trị khả thi |
| ----- | :---: | ----- |
| `result,label` | Int | **0**: Bình thường  ,  **1**: Vi phạm ,  **21**: Báo chí không cấp phép,   **22**: Có khả năng giả mạo |
| `isActive` | Int | **0**: Không hoạt động/Offline, **1**: Đang hoạt động/Online. |
| `typeDomain` | String | Nhãn phân loại thể loại nội dung (10 nhãn, được mô tả rõ ở mục 6.3)  |
| `typeId` | Int | ID tương ứng với `typeDomain`. Ví dụ: **\-1**: Không hoạt động, **0:** Báo chí;tin tức ,  **1: Nội dung 18+**. |
| `officialDomain` | String | Tên miền gốc hoặc thương hiệu bị giả mạo (nếu có). |
| `modelUsed` | String | Định danh mô hình đã thực hiện đánh giá (v1\_hybrid\_inactive, v2\_multitask\_segment\_hf) |
| `lastUpdate` | String | Ngày cập nhật kết quả cuối cùng (Format: DD/MM/YYYY). |
| `matchedKeywords` | List | Danh sách từ khóa kiểu dict chứa từ khóa, thể loại của từ khóa, mức độ nhạy cảm, vi phạm của từ khóa |

### 

### **6.2 Chi tiết  theo từng mô hình** 

#### **6.2.1 Mô hình học lai** 

* Định danh trong hệ thống : v1\_hybrid\_inactive  
* Dự đoán của mô hình dựa trên các đặc trưng kỹ thuật được mô tả trong bảng sau:

| Trường | Kiểu | Mô tả |
| ----- | :---: | ----- |
| `entropy` | Float | Độ hỗn loạn của chuỗi ký tự (Entropy càng cao càng có khả năng vi phạm). |
| `percentageDigits` | Int | Tỷ lệ chữ số xuất hiện trong tên miền (%). |
| `domainLength` | Int | Tổng độ dài của chuỗi tên miền. |
| `specialChars` | Int | Số lượng ký tự đặc biệt (dấu gạch ngang). |
| `TLD` | Bool | True: Thuộc danh sách tên miền giá rẻ False: Không thuộc tên miền giá rẻ |
| `subdomainDepth` | Int  | Độ sâu của tên miền phụ  |
| `ttlValue` | Int | Giá trị Time To Live (-1 nếu không thể truy vấn DNS). |
| `ipCount` | Int | Số lượng địa chỉ IP đang trỏ tới. |
| `uniqueAddresses` | Int | Số lượng địa chỉ IP duy nhất trong lịch sử. |
| `uniqueHostnames` | Int | Số lượng Hostname duy nhất liên kết. |
| `passiveDNSLen` | Int | Độ dài dữ liệu Passive DNS thu thập được. |
| `asnSwitch` | Int | Số lần thay đổi số hiệu mạng (ASN) trong lịch sử. |

#### 

#### **6.2.2 Mô hình học đa tác vụ** 

* Định danh trong hệ thống: `v2_multitask_segment_hf`  
* Kết quả dự đoán dựa trên các phân đoạn nội dung của website, các trường cần quan tâm:   
  * flagSegment: Đoạn nội dung được mô hình dự đoán là vi phạm.  
  * probabilities\_recheck:  xác suất hậu kiểm lại bằng model học lai trên các đặc trưng kỹ thuật. ( ví dụ \[0.38, 0.61\], trong đó: **0.39:** xác suất nhãn 0, **0.61:** xác suất nhãn 1\)  
    

### **6.3 Danh mục phân loại** 

* Phân loại đánh giá mô hình

### 

| typeId | typeDomain | Mô tả  |
| :---: | :---: | ----- |
| \-1  | Không hoạt động  | Tên miền không hoạt động  |
| 0  | Báo chí, tin tức | Các trang báo, tạp chí điện tử, kênh truyền thông đưa tin tức, phân tích thời sự, chính trị, xã hội, |
| 1 | Nội dung người lớn, 18+  | Chứa nội dung nhạy cảm, người lớn, khiêu dâm, hoặc bán sản phẩm phục vụ tình dục |
| 2 | Cờ bạc,cá cược   | Chứa nội dung liên quan đến cá cược thể thao, xổ số, đánh bài.. |
| 3 | Vay tín dụng  | Trang cho vay tiền mặt, ứng tiền online,tín dụng cá nhân hoặc tài chính tiêu dùng |
| 4 | Đầu tư tài chính, tiền ảo | Trang cung cấp thông tin, dịch vụ hoặc quảng bá về đầu tư tài chính, tiền mã hóa,... |
| 5 |  Tổ chức nhà nước, giáo dục, y tế, hành chính  | Website của cơ quan nhà nước, bệnh viện, trường học, tổ chức hành chính |
| 6  | Trang TMĐT | Trang thương mại điện tử hoặc cửa hàng online bán các sản phẩm. |
| 7 | Mạng xã hội, diễn đàn, cộng đồng,blog cá nhân  | Các mạng xã hội, diễn đàn, trang chia sẻ hoặc blog cá nhân, nơi người dùng có thể tạo nội dung, bình luận, đăng bài, hoặc thảo luận. |
| 8 | Game, giải trí trực tuyến, mua bán tài khoản  | Trang về game online, offline, ứng dụng giải trí, hoặc giao dịch tài khoản game,vật phẩm, nhân vật |
| 9 | Chưa xác định | Các trang hoạt động nhưng không thuộc bất kỳ loại nào bên trên |

###  

* Phân loại danh sách từ khóa

| type\_keyword\_id | name | description |
| ----- | ----- | ----- |
| 8 | Y tế | Tập từ khóa liên quan đến lĩnh vực y tế, bao gồm bệnh lý, điều trị, chăm sóc sức khỏe và hệ thống y tế. |
| 7 | Khiêu dâm | Tập từ khóa liên quan đến nội dung khiêu dâm và nhạy cảm. |
| 6 | Cờ bạc | Tập từ khóa liên quan đến hoạt động cờ bạc, bao gồm cá cược, trò chơi may rủi và nền tảng liên quan. |
| 5 | Chính quyền | Tập từ khóa liên quan đến hoạt động quản lý nhà nước, bao gồm cơ quan hành chính, chính sách công, pháp luật và điều hành. |
| 4 | Giáo dục | Tập từ khóa liên quan đến hệ thống giáo dục, bao gồm trường học, chương trình đào tạo, giảng dạy và chính sách giáo dục. |
| 3 | Ngân hàng | Tập từ khóa liên quan đến lĩnh vực ngân hàng, bao gồm tài chính, tín dụng, thanh toán, lãi suất và dịch vụ tài chính. |
| 2 | Báo chí | Tập từ khóa liên quan đến hoạt động báo chí, bao gồm tin tức, truyền thông, cơ quan báo chí, phóng viên và nội dung xuất bản. |
| 1 | Đại hội Đảng | Tập từ khóa liên quan đến Đại hội Đảng, bao gồm các thuật ngữ về sự kiện, nhân vật, văn kiện, chính sách. |

