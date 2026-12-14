package common;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Map;

public class Paging {

    private int pageSize = 10;
    private int pageBlock = 10;
    private int count;
    private int currentPage;
    private int pageCount;
    private int startRow;
    private int endRow;
    private int startPage;
    private int endPage;
    private String pageParam = "pageNum";

    // 전체 건수와 요청 페이지를 기준으로 조회 범위 계산
    public Paging(String pageNum, int count) {
        this(pageNum, count, "pageNum");
    }

    // 한 화면에 두 개의 목록이 있는 경우 페이지 번호를 구분
    public Paging(String pageNum, int count, String pageParam) {
        this.pageParam = pageParam;
        this.count = Math.max(0, count);
        pageCount = this.count / pageSize + (this.count % pageSize == 0 ? 0 : 1);
        currentPage = 1;
        try {
            currentPage = Integer.parseInt(pageNum);
        } catch(NumberFormatException e) {
            currentPage = 1;
        }
        currentPage = Math.max(1, Math.min(currentPage, Math.max(1, pageCount)));
        startRow = (currentPage - 1) * pageSize + 1;
        endRow = (int)Math.min((long)startRow + pageSize - 1, this.count);
        startPage = (currentPage - 1) / pageBlock * pageBlock + 1;
        endPage = Math.min(startPage + pageBlock - 1, pageCount);
    }

    public int getCount() { return count; }
    public int getCurrentPage() { return currentPage; }
    public int getPageCount() { return pageCount; }
    public int getStartRow() { return startRow; }
    public int getEndRow() { return endRow; }
    public int getStartPage() { return startPage; }
    public int getEndPage() { return endPage; }

    // 페이지 이동 시 검색 및 정렬 조건 유지
    public String getPageUrl(String path, Map<String, String[]> params, int page) {
        StringBuilder url = new StringBuilder(path);
        url.append("?").append(URLEncoder.encode(pageParam, StandardCharsets.UTF_8)).append("=").append(page);
        for(Map.Entry<String, String[]> entry : params.entrySet()) {
            if(pageParam.equals(entry.getKey())) continue;
            for(String value : entry.getValue()) {
                url.append("&").append(URLEncoder.encode(entry.getKey(), StandardCharsets.UTF_8));
                url.append("=").append(URLEncoder.encode(value, StandardCharsets.UTF_8));
            }
        }
        return url.toString();
    }
}
