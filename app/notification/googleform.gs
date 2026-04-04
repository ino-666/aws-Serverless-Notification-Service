function onFormSubmit(e) {
  // API Gateway のエンドポイント URL
  var url = PropertiesService.getScriptProperties().getProperty("API_URL");

  var itemResponses = e.response.getItemResponses();

  var data = {};

  itemResponses.forEach(function(item) {
    var question = item.getItem().getTitle();
    var answer = item.getResponse();

    // チェックボックス対応（配列 → 文字列）
    if (Array.isArray(answer)) {
      answer = answer.join(", ");
    }

    data[question] = answer;
  });

UrlFetchApp.fetch(url, {
  method: "post",
  contentType: "application/json",
  payload: JSON.stringify(data),
  muteHttpExceptions: true
});
}