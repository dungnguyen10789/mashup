#!/bin/bash

ACCESS_TOKEN=$(./create_token.sh)
DEVICE_TOKEN="cUPi3O4RbkSOosuCtjUDwI:APA91bGVfnQWp8FQ5r6cbbUxE2tzsgB58ewQk20ZxqgUSmOsrDNHmJ3SOOCR6m466C77Sq-BtxU2B6jE41hAxn6dPenvgxgLLcRccbAcNhDddEtRNlcTfIQ"
PROJECT_ID="mashup-495e3"

if [ -z "$ACCESS_TOKEN" ]; then
  echo "❌ Missing ACCESS_TOKEN. Usage: ./node devtools/firebase/messaging/run.js <ACCESS_TOKEN>"
  exit 1
fi

JSON=$(cat <<EOF
{
  "message": {
    "token": "$DEVICE_TOKEN",
    "notification": {
      "title": "Mashup",
      "body": "New message!"
    },
    "data": {
      "screen": "chat",
      "id": "123"
    }
  }
}
EOF
)

# curl -X POST \
#   -H "Authorization: Bearer $ACCESS_TOKEN" \
#   -H "Content-Type: application/json" \
#   -d "$JSON" \
#   "https://fcm.googleapis.com/v1/projects/$PROJECT_ID/messages:send"

#   curl -H "Authorization: Bearer ya29.c.c0AYnqXlgIEND5o1ae8TaHxVqt2o_VXy2IYVzOzBFFezmwZMY2epKNhFyk2I-q8iXDqt3_IlWtBZMXkowydjbaGkHMDBhgsBFP_C4qp66Bu8AKBPOF7cNF_MbxVJd3CG2S3RoMmPhVLPuuwIFjd-DX4nQTbS5LyUeK_YYJ3isetMt99MEU5PRcvsyU4Bm1GttoRZgpYtnXQ4wXgMnMq8VoZa5j0Iur7kglQd5Db5nQmKU2WdG316Vi1G0q0q4YEFARAE2BY2GoTV3q_dff7omVG-sv89dFeOQGShcxhiGsVRn5F4QtbomGzD6tRM76jmG-Eh2QBhfgyQPG6w1VLMOIFVwi-eJibCb42zq5ZOf-pxl1oEq8DfMTOPUG384K-flze42tZZtim7x4ln1xq6ra8l8se445OZczjRJrWII-u5x56m-Wv8dmRaag8l5_bQI9SuXeot4hlQtR59cXoMj-47p_zttwpiaugX4hVnRtn0z_v8FrXiMSgXqXUmnn8b3ql6z6XddadxfO_FaJ4Z6ydhYJUspZgXIW9bIZnfn-OtziRaZwRIwFxQruzuJQWx-bmO68-c7jqievV1ZwMOfQXU6UabW49dl_JBFUUMsFSed4jnXZQBkrt_3SBVS2V7F9JnRgb41W_085i1Jj7etQjI7bdOplrsgl1UZVYfiJmd1eZ0v1j68xgyezYBkFsxaY188M-bp-Wz-p3Ykf5BMW9qdOjimhF9fZ9l68JgBIy9On0nvIk_cBQledV-fmkc5zQwMkSII2RuSzkrlYwOX7Iv5O6yRqp5cJRInJVuXsJfXg6xJWo484dk2wFdW09Jn48_tMIe20BXl7oOjB9IejWqqJ7k1WWXYye3mofa0g9qI4usqjbd2wk98M5Z92zv548JuSp1FmigFQJezFZaf1uI1-sfiM0zYBxY5zhhdmh2_Xgdie34ckVZSbbM10U3B1bU06jo9-bzXbI5Rz3da1krOM_d8uU5M4zUsx4F93nnhe4yo12ZIRnw-" \
#      https://www.googleapis.com/oauth2/v1/tokeninfo

#      curl -X POST https://fcm.googleapis.com/v1/projects/mashup-495e3/messages:send \
# -H "Authorization: Bearer ya29.c.c0AYnqXlgIEND5o1ae8TaHxVqt2o_VXy2IYVzOzBFFezmwZMY2epKNhFyk2I-q8iXDqt3_IlWtBZMXkowydjbaGkHMDBhgsBFP_C4qp66Bu8AKBPOF7cNF_MbxVJd3CG2S3RoMmPhVLPuuwIFjd-DX4nQTbS5LyUeK_YYJ3isetMt99MEU5PRcvsyU4Bm1GttoRZgpYtnXQ4wXgMnMq8VoZa5j0Iur7kglQd5Db5nQmKU2WdG316Vi1G0q0q4YEFARAE2BY2GoTV3q_dff7omVG-sv89dFeOQGShcxhiGsVRn5F4QtbomGzD6tRM76jmG-Eh2QBhfgyQPG6w1VLMOIFVwi-eJibCb42zq5ZOf-pxl1oEq8DfMTOPUG384K-flze42tZZtim7x4ln1xq6ra8l8se445OZczjRJrWII-u5x56m-Wv8dmRaag8l5_bQI9SuXeot4hlQtR59cXoMj-47p_zttwpiaugX4hVnRtn0z_v8FrXiMSgXqXUmnn8b3ql6z6XddadxfO_FaJ4Z6ydhYJUspZgXIW9bIZnfn-OtziRaZwRIwFxQruzuJQWx-bmO68-c7jqievV1ZwMOfQXU6UabW49dl_JBFUUMsFSed4jnXZQBkrt_3SBVS2V7F9JnRgb41W_085i1Jj7etQjI7bdOplrsgl1UZVYfiJmd1eZ0v1j68xgyezYBkFsxaY188M-bp-Wz-p3Ykf5BMW9qdOjimhF9fZ9l68JgBIy9On0nvIk_cBQledV-fmkc5zQwMkSII2RuSzkrlYwOX7Iv5O6yRqp5cJRInJVuXsJfXg6xJWo484dk2wFdW09Jn48_tMIe20BXl7oOjB9IejWqqJ7k1WWXYye3mofa0g9qI4usqjbd2wk98M5Z92zv548JuSp1FmigFQJezFZaf1uI1-sfiM0zYBxY5zhhdmh2_Xgdie34ckVZSbbM10U3B1bU06jo9-bzXbI5Rz3da1krOM_d8uU5M4zUsx4F93nnhe4yo12ZIRnw-" \
# -H "Content-Type: application/json" \
# -d '{
#   "message": {
#     "token": "cUPi3O4RbkSOosuCtjUDwI:APA91bGVfnQWp8FQ5r6cbbUxE2tzsgB58ewQk20ZxqgUSmOsrDNHmJ3SOOCR6m466C77Sq-BtxU2B6jE41hAxn6dPenvgxgLLcRccbAcNhDddEtRNlcTfIQ",
#     "notification": {
#       "title": "Chào bạn",
#       "body": "Tin nhắn thử nghiệm"
#     }
#   }
# }'

# curl -H "Authorization: Bearer ya29.c.c0AYnqXlgIEND5o1ae8TaHxVqt2o_VXy2IYVzOzBFFezmwZMY2epKNhFyk2I-q8iXDqt3_IlWtBZMXkowydjbaGkHMDBhgsBFP_C4qp66Bu8AKBPOF7cNF_MbxVJd3CG2S3RoMmPhVLPuuwIFjd-DX4nQTbS5LyUeK_YYJ3isetMt99MEU5PRcvsyU4Bm1GttoRZgpYtnXQ4wXgMnMq8VoZa5j0Iur7kglQd5Db5nQmKU2WdG316Vi1G0q0q4YEFARAE2BY2GoTV3q_dff7omVG-sv89dFeOQGShcxhiGsVRn5F4QtbomGzD6tRM76jmG-Eh2QBhfgyQPG6w1VLMOIFVwi-eJibCb42zq5ZOf-pxl1oEq8DfMTOPUG384K-flze42tZZtim7x4ln1xq6ra8l8se445OZczjRJrWII-u5x56m-Wv8dmRaag8l5_bQI9SuXeot4hlQtR59cXoMj-47p_zttwpiaugX4hVnRtn0z_v8FrXiMSgXqXUmnn8b3ql6z6XddadxfO_FaJ4Z6ydhYJUspZgXIW9bIZnfn-OtziRaZwRIwFxQruzuJQWx-bmO68-c7jqievV1ZwMOfQXU6UabW49dl_JBFUUMsFSed4jnXZQBkrt_3SBVS2V7F9JnRgb41W_085i1Jj7etQjI7bdOplrsgl1UZVYfiJmd1eZ0v1j68xgyezYBkFsxaY188M-bp-Wz-p3Ykf5BMW9qdOjimhF9fZ9l68JgBIy9On0nvIk_cBQledV-fmkc5zQwMkSII2RuSzkrlYwOX7Iv5O6yRqp5cJRInJVuXsJfXg6xJWo484dk2wFdW09Jn48_tMIe20BXl7oOjB9IejWqqJ7k1WWXYye3mofa0g9qI4usqjbd2wk98M5Z92zv548JuSp1FmigFQJezFZaf1uI1-sfiM0zYBxY5zhhdmh2_Xgdie34ckVZSbbM10U3B1bU06jo9-bzXbI5Rz3da1krOM_d8uU5M4zUsx4F93nnhe4yo12ZIRnw-" \
#      https://firebase.googleapis.com/v1beta1/projects