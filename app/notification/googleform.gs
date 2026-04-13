function onFormSubmit(e) {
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

  var res = UrlFetchApp.fetch(url, {
    method: "post",
    contentType: "application/json",
    payload: JSON.stringify(data),
    muteHttpExceptions: true
  });

  Logger.log(res.getResponseCode());
  Logger.log(res.getContentText());
}