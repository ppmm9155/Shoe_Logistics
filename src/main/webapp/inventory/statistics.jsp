<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="common.AuthCheck" %>
<%@ page import="common.HtmlUtil" %>
<%@ page import="common.StorageUtil" %>
<%@ page import="masterdata.bean.StorageBean" %>
<%@ page import="masterdata.dao.StorageDAO" %>
<%@ page import="inventory.dao.StockIODAO" %>
<%@ page import="user.dao.StorageManagerDAO" %>
<%@ page import="user.bean.StorageManagerBean" %>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 로그인 및 권한 확인 (1: 관리자, 3: 창고 관리자)
    String userId = (String) session.getAttribute("user_id");
    if (userId == null || userId.isBlank()) {
        response.sendRedirect(request.getContextPath() + "/user/login.jsp");
        return;
    }

    boolean isAdmin = AuthCheck.hasPermission(userId, 1);
    boolean isStorageManager = AuthCheck.hasPermission(userId, 3);

    if (!isAdmin && !isStorageManager) {
%>
        <script>
            alert("접근 권한이 없습니다.");
            location.href = "<%= request.getContextPath() %>/common/dashboard.jsp";
        </script>
<%
        return;
    }

    // 2. 권한별 조회 대상 창고(storageId) 결정
    long storageId = 0L;
    String scopeLabel = "전체 창고";
    StorageDAO storageDao = StorageDAO.getInstance();
    ArrayList<StorageBean> storageList = new ArrayList<StorageBean>();

    if (isStorageManager) {
        StorageManagerBean smb = StorageManagerDAO.getInstance().getStorageManager(userId);
        if (smb == null || smb.getStorage_id() <= 0) {
%>
            <script>
                alert("담당 창고 정보가 확인되지 않습니다.");
                location.href = "<%= request.getContextPath() %>/common/dashboard.jsp";
            </script>
<%
            return;
        }
        storageId = smb.getStorage_id();
        StorageBean assignedStorage = storageDao.getStorage(storageId);
        scopeLabel = StorageUtil.label(assignedStorage == null ? "담당 창고" : assignedStorage.getStorage_name(), storageId);
    } else if (isAdmin) {
        String storageParam = request.getParameter("storageId");
        if (storageParam != null && !storageParam.trim().isEmpty()) {
            try {
                storageId = Long.parseLong(storageParam.trim());
                if(storageId < 0 || storageId > 9999999999L){
                    throw new NumberFormatException();
                }
            } catch (NumberFormatException e) {
                response.sendError(400, "창고 번호를 확인해 주세요.");
                return;
            }
        }

        // 운영중지 창고도 과거 물류 이력 조회 가능
        storageList = storageDao.searchStorage("", "");
        if(storageId > 0){
            StorageBean selectedStorage = null;
            for(StorageBean sb : storageList){
                if(sb.getStorage_id() == storageId){
                    selectedStorage = sb;
                    break;
                }
            }
            if(selectedStorage == null){
                response.sendError(400, "선택한 창고를 확인해 주세요.");
                return;
            }
            scopeLabel = StorageUtil.label(selectedStorage.getStorage_name(), storageId);
        }
    }

    // 3. 조회 기간 설정 (기본값: 오늘 기준 최근 30일)
    LocalDate today = LocalDate.now();
    String defaultEnd = today.toString();
    String defaultStart = today.minusDays(29).toString();

    String startDate = request.getParameter("startDate");
    String endDate = request.getParameter("endDate");
    if (startDate == null || startDate.trim().isEmpty()) {
        startDate = defaultStart;
    }
    if (endDate == null || endDate.trim().isEmpty()) {
        endDate = defaultEnd;
    }

    // 최근 7일, 30일, 90일 빠른 조회
    String period = request.getParameter("period");
    if("7".equals(period) || "30".equals(period) || "90".equals(period)){
        startDate = today.minusDays(Integer.parseInt(period) - 1).toString();
        endDate = defaultEnd;
    }

    // 날짜 형식 및 조회 범위 검사
    try{
        if(!startDate.matches("[0-9]{4}-[0-9]{2}-[0-9]{2}")
                || !endDate.matches("[0-9]{4}-[0-9]{2}-[0-9]{2}")
                || LocalDate.parse(startDate).isAfter(LocalDate.parse(endDate))
                || LocalDate.parse(startDate).getYear() < 1
                || LocalDate.parse(endDate).getYear() < 1){
            throw new IllegalArgumentException();
        }
    }catch(RuntimeException e){
        response.sendError(400, "조회 기간을 확인해 주세요.");
        return;
    }

    // 선택된 기간에 맞는 빠른 조회 버튼 표시
    int selectedPeriod = 0;
    if(defaultEnd.equals(endDate)){
        for(int days : new int[]{7, 30, 90}){
            if(today.minusDays(days - 1).toString().equals(startDate)){
                selectedPeriod = days;
            }
        }
    }

    // 4. StockIODAO 통계 메서드 3종 호출
    StockIODAO stockDao = StockIODAO.getInstance();
    Map<String, Long> summary = stockDao.getStatSummary(storageId, startDate, endDate);
    ArrayList productStats = stockDao.getProductIoStats(storageId, startDate, endDate);
    ArrayList dailyStats = stockDao.getDailyIoStats(storageId, startDate, endDate);
    ArrayList<HashMap<String, Object>> storageStats = isAdmin ? stockDao.getStorageIoStats(storageId, startDate, endDate) : null;

    // 출고 실적이 있는 SKU를 출고 수량 내림차순으로 정렬
    ArrayList<HashMap> topProducts = new ArrayList<HashMap>();
    for(Object item : productStats){
        HashMap row = (HashMap)item;
        if(((Long)row.get("out_qty")) > 0){
            topProducts.add(row);
        }
    }
    Collections.sort(topProducts, (a, b) -> {
        int result = Long.compare((Long)b.get("out_qty"), (Long)a.get("out_qty"));
        if(result == 0){
            return Long.compare((Long)a.get("product_id"), (Long)b.get("product_id"));
        }
        return result;
    });

    // Chart.js용 배열 문자열 생성 (차트는 날짜 오름차순으로 표시)
    StringBuilder chartLabels = new StringBuilder("[");
    StringBuilder chartInData = new StringBuilder("[");
    StringBuilder chartOutData = new StringBuilder("[");

    for (int i = dailyStats.size() - 1; i >= 0; i--) {
        HashMap row = (HashMap) dailyStats.get(i);
        if (chartLabels.length() > 1) {
            chartLabels.append(",");
            chartInData.append(",");
            chartOutData.append(",");
        }
        chartLabels.append("\"").append(row.get("io_date")).append("\"");
        chartInData.append(row.get("in_qty"));
        chartOutData.append(row.get("out_qty"));
    }
    chartLabels.append("]");
    chartInData.append("]");
    chartOutData.append("]");

    request.setAttribute("pageTitle", "입출고 및 재고 통계");
%>
<%@ include file="/common/top.jsp" %>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<style>
    .stat-sub-info { color: #555; font-size: 14px; margin-bottom: 16px; }
    .stat-filter-box { background: #f8f9fa; border: 1px solid #ddd; padding: 14px; border-radius: 6px; margin-bottom: 20px; display: flex; flex-wrap: wrap; align-items: center; gap: 12px; }
    .stat-period-buttons { display: flex; flex-wrap: wrap; gap: 8px; width: 100%; }
    .stat-filter-box label { font-weight: bold; }
    .stat-filter-box input, .stat-filter-box select { padding: 6px 10px; }
    .stat-summary-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; margin-bottom: 24px; }
    .stat-card { border: 1px solid #ddd; border-radius: 8px; padding: 16px; background: #fff; }
    .stat-card-title { font-size: 13px; color: #666; margin-bottom: 8px; }
    .stat-card-value { font-size: 22px; font-weight: bold; }
    .stat-card-sub { font-size: 12px; color: #888; margin-top: 6px; }
    .text-in { color: #1971c2; }
    .text-out { color: #e8590c; }
    .text-warn { color: #c92a2a; }
    .stat-section { margin-bottom: 28px; }
    .stat-section h3 { margin-bottom: 10px; border-left: 4px solid #333; padding-left: 8px; font-size: 16px; }
    .stat-chart-wrap { border: 1px solid #ddd; border-radius: 8px; padding: 16px; background: #fff; height: 300px; }
    .stat-table { width: 100%; border-collapse: collapse; font-size: 14px; background: #fff; }
    .stat-table th, .stat-table td { border: 1px solid #ddd; padding: 9px 10px; text-align: center; }
    .stat-table th { background: #f1f3f5; }
    .stat-table td.left { text-align: left; }
    .badge-low { background: #ffe3e3; color: #c92a2a; padding: 2px 7px; border-radius: 4px; font-weight: bold; font-size: 12px; }
    .badge-ok { background: #ebfbee; color: #2b8a3e; padding: 2px 7px; border-radius: 4px; font-size: 12px; }
    @media (max-width: 900px) {
        .stat-summary-grid { grid-template-columns: repeat(2, 1fr); }
    }
</style>

<h2>입출고 및 재고 통계</h2>
<div class="stat-sub-info">
    조회 범위: <strong class="<%=storageId > 0 ? "storage-label " + StorageUtil.colorClass(storageId) : ""%>"><%= HtmlUtil.escape(scopeLabel) %></strong> |
    조회 기간: <strong><%= HtmlUtil.escape(startDate) %> ~ <%= HtmlUtil.escape(endDate) %></strong>
</div>

<!-- 검색 조건 폼 -->
<form method="get" action="statistics.jsp" class="stat-filter-box">
    <div class="stat-period-buttons">
        <% for(int days : new int[]{7, 30, 90}){ %>
            <button type="submit" name="period" value="<%=days%>" formnovalidate
                class="<%=selectedPeriod == days ? "btn" : "btn line"%>">최근 <%=days%>일</button>
        <% } %>
    </div>
    <div>
        <label for="startDate">시작일</label>
        <input type="date" id="startDate" name="startDate" value="<%= HtmlUtil.escape(startDate) %>" required>
    </div>

    <div>
        <label for="endDate">종료일</label>
        <input type="date" id="endDate" name="endDate" value="<%= HtmlUtil.escape(endDate) %>" required>
    </div>

    <% if (isAdmin) { %>
        <div>
            <label for="storageId">창고 선택</label>
            <select id="storageId" name="storageId">
                <option value="0" <%=storageId == 0 ? "selected" : ""%>>전체 창고</option>
                <% for(StorageBean sb : storageList){ %>
                    <option value="<%=sb.getStorage_id()%>" <%=storageId == sb.getStorage_id() ? "selected" : ""%>>
                        <%=HtmlUtil.escape(StorageUtil.label(sb.getStorage_name(), sb.getStorage_id()))%><%="N".equals(sb.getStatus()) ? " (운영중지)" : ""%>
                    </option>
                <% } %>
            </select>
        </div>
    <% } %>

    <button type="submit" class="btn">조회</button>
</form>

<!-- 1. 상단 핵심 요약 카드 -->
<div class="stat-summary-grid">
    <div class="stat-card">
        <div class="stat-card-title">기간 내 총 입고 수량</div>
        <div class="stat-card-value text-in"><%= String.format("%,d", summary.get("in_qty")) %> 켤레</div>
        <div class="stat-card-sub">입고 건수: <%= String.format("%,d", summary.get("in_count")) %>건</div>
    </div>
    <div class="stat-card">
        <div class="stat-card-title">기간 내 총 출고 수량</div>
        <div class="stat-card-value text-out"><%= String.format("%,d", summary.get("out_qty")) %> 켤레</div>
        <div class="stat-card-sub">출고 건수: <%= String.format("%,d", summary.get("out_count")) %>건</div>
    </div>
    <div class="stat-card">
        <div class="stat-card-title">현재 총 보유 재고</div>
        <div class="stat-card-value"><%= String.format("%,d", summary.get("total_stock")) %> 켤레</div>
        <div class="stat-card-sub">실시간 창고 재고 합계</div>
    </div>
    <div class="stat-card">
        <div class="stat-card-title">안전 재고 미만 품목</div>
        <div class="stat-card-value <%= (summary.get("low_stock_count") > 0) ? "text-warn" : "" %>">
            <%= String.format("%,d", summary.get("low_stock_count")) %> 건
        </div>
        <div class="stat-card-sub">발주 검토 필요 항목</div>
    </div>
</div>

<!-- 2. 일별 입출고 추이 차트 -->
<div class="stat-section">
    <h3>일별 입출고 추이</h3>
    <div class="stat-chart-wrap">
        <% if (dailyStats.isEmpty()) { %>
            <p style="text-align:center; color:#777; padding-top:110px;">선택한 기간 내 입출고 내역이 없습니다.</p>
        <% } else { %>
            <canvas id="dailyIoChart"></canvas>
        <% } %>
    </div>
</div>

<!-- 창고별 입출고량 비교 (관리자 전용) -->
<% if(isAdmin){ %>
<div class="stat-section">
    <h3>창고별 입출고량 비교</h3>
    <div class="stat-chart-wrap">
        <% if(storageStats == null){ %>
            <p>창고별 통계 조회 중 오류가 발생했습니다.</p>
        <% }else if(storageStats.isEmpty()){ %>
            <p>조회된 창고가 없습니다.</p>
        <% }else{ %>
            <canvas id="storageIoChart"></canvas>
        <% } %>
    </div>
    <% if(storageStats != null && !storageStats.isEmpty()){ %>
        <div id="storageIoData" hidden>
            <% for(HashMap<String, Object> row : storageStats){ 
                long statStorageId = (Long)row.get("storage_id");
            %>
                <span class="<%=StorageUtil.colorClass(statStorageId)%>"
                      data-label="<%=HtmlUtil.escape(StorageUtil.label((String)row.get("storage_name"), statStorageId))%>"
                      data-in="<%=row.get("in_qty")%>" data-out="<%=row.get("out_qty")%>"></span>
            <% } %>
        </div>
        <script>
            var storageRows = Array.from(document.querySelectorAll("#storageIoData span"));
            new Chart(document.getElementById("storageIoChart"), {
                type: "bar",
                data: {
                    labels: storageRows.map(function(row){ return row.dataset.label; }),
                    datasets: [
                        { label: "입고 수량", data: storageRows.map(function(row){ return Number(row.dataset.in); }), backgroundColor: "rgba(25, 113, 194, 0.7)" },
                        { label: "출고 수량", data: storageRows.map(function(row){ return Number(row.dataset.out); }), backgroundColor: "rgba(232, 89, 12, 0.7)" }
                    ]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: { beginAtZero: true },
                        x: {
                            ticks: {
                                color: function(context){
                                    var row = storageRows[context.tick ? context.tick.value : context.index];
                                    return row ? getComputedStyle(row).color : "#555";
                                }
                            }
                        }
                    }
                }
            });
        </script>
    <% } %>
</div>
<% } %>

<!-- 상품별 출고량 TOP 5 -->
<div class="stat-section">
    <h3>상품별 출고량 TOP 5</h3>
    <div class="stat-chart-wrap">
        <% if(topProducts.isEmpty()){ %>
            <p style="text-align:center; color:#777; padding-top:110px;">선택한 기간 내 출고 내역이 없습니다.</p>
        <% }else{ %>
            <canvas id="topProductChart"></canvas>
        <% } %>
    </div>
    <% if(!topProducts.isEmpty()){ %>
        <div id="topProductData" hidden>
            <% for(int i = 0; i < Math.min(5, topProducts.size()); i++){
                HashMap row = topProducts.get(i);
                String productLabel = row.get("product_name") + " (" + row.get("sku_code") + ")";
            %>
                <span data-label="<%=HtmlUtil.escape(productLabel)%>" data-out="<%=row.get("out_qty")%>"></span>
            <% } %>
        </div>
        <script>
            var productRows = Array.from(document.querySelectorAll("#topProductData span"));
            new Chart(document.getElementById("topProductChart"), {
                type: "bar",
                data: {
                    labels: productRows.map(function(row){ return row.dataset.label; }),
                    datasets: [
                        { label: "출고 수량", data: productRows.map(function(row){ return Number(row.dataset.out); }), backgroundColor: "rgba(232, 89, 12, 0.7)" }
                    ]
                },
                options: {
                    indexAxis: "y",
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: { x: { beginAtZero: true } }
                }
            });
        </script>
    <% } %>
</div>

<!-- 3. 일자별 입출고 상세 표 -->
<div class="stat-section">
    <h3>일자별 입출고 집계</h3>
    <table class="stat-table">
        <thead>
            <tr>
                <th>일자</th>
                <th>입고 수량</th>
                <th>출고 수량</th>
                <th>순변동 (입고 - 출고)</th>
            </tr>
        </thead>
        <tbody>
            <% if (dailyStats.isEmpty()) { %>
                <tr><td colspan="4">조회된 일자별 내역이 없습니다.</td></tr>
            <% } else {
                for (int i = 0; i < dailyStats.size(); i++) {
                    HashMap d = (HashMap) dailyStats.get(i);
                    long netQty = ((Long) d.get("net_qty")).longValue();
            %>
                <tr>
                    <td><%= HtmlUtil.escape(String.valueOf(d.get("io_date"))) %></td>
                    <td class="text-in">+<%= String.format("%,d", d.get("in_qty")) %></td>
                    <td class="text-out">-<%= String.format("%,d", d.get("out_qty")) %></td>
                    <td><strong><%= (netQty > 0 ? "+" : "") + String.format("%,d", netQty) %></strong></td>
                </tr>
            <%  }
               } %>
        </tbody>
    </table>
</div>

<!-- 4. 상품별 입출고 및 재고 현황 테이블 -->
<div class="stat-section">
    <h3>상품별 입출고 및 현재 재고 현황</h3>
    <table class="stat-table">
        <thead>
            <tr>
                <th>SKU 코드</th>
                <th>브랜드</th>
                <th>상품명</th>
                <th>사이즈</th>
                <th>색상</th>
                <th>입고(건/수량)</th>
                <th>출고(건/수량)</th>
                <th>현재 재고</th>
                <th>안전 재고</th>
                <th>재고 상태</th>
            </tr>
        </thead>
        <tbody>
            <% if (productStats.isEmpty()) { %>
                <tr><td colspan="10">조회된 상품 통계 데이터가 없습니다.</td></tr>
            <% } else {
                for (int i = 0; i < productStats.size(); i++) {
                    HashMap p = (HashMap) productStats.get(i);
                    long curQty = ((Long) p.get("cur_qty")).longValue();
                    long safetyQty = ((Long) p.get("safety_qty")).longValue();
                    boolean isLow = curQty < safetyQty;
            %>
                <tr>
                    <td><%= HtmlUtil.escape(String.valueOf(p.get("sku_code"))) %></td>
                    <td><%= HtmlUtil.escape(String.valueOf(p.get("brand"))) %></td>
                    <td class="left"><%= HtmlUtil.escape(String.valueOf(p.get("product_name"))) %></td>
                    <td><%= p.get("shoe_size") %></td>
                    <td><%= HtmlUtil.escape(String.valueOf(p.get("color"))) %></td>
                    <td class="text-in"><%= p.get("in_cnt") %>건 / <%= String.format("%,d", p.get("in_qty")) %></td>
                    <td class="text-out"><%= p.get("out_cnt") %>건 / <%= String.format("%,d", p.get("out_qty")) %></td>
                    <td><strong><%= String.format("%,d", curQty) %></strong></td>
                    <td><%= String.format("%,d", safetyQty) %></td>
                    <td>
                        <% if (isLow) { %>
                            <span class="badge-low">부족</span>
                        <% } else { %>
                            <span class="badge-ok">정상</span>
                        <% } %>
                    </td>
                </tr>
            <%  }
               } %>
        </tbody>
    </table>
</div>

<% if (!dailyStats.isEmpty()) { %>
<script>
    const ctx = document.getElementById('dailyIoChart').getContext('2d');
    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: <%= chartLabels.toString() %>,
            datasets: [
                {
                    label: '입고 수량',
                    data: <%= chartInData.toString() %>,
                    backgroundColor: 'rgba(25, 113, 194, 0.7)'
                },
                {
                    label: '출고 수량',
                    data: <%= chartOutData.toString() %>,
                    backgroundColor: 'rgba(232, 89, 12, 0.7)'
                }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            scales: {
                y: { beginAtZero: true }
            }
        }
    });
</script>
<% } %>

<%@ include file="/common/bottom.jsp" %>