package common;

public class HtmlUtil {

    private HtmlUtil() {
    }

    // HTML 본문과 큰따옴표로 감싼 속성에 출력할 값을 변환
    public static String escape(String value) {
        if (value == null) {
            return "";
        }

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
}
