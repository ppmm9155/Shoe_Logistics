<%@page import="common.AuthCheck"%>
<%@page import="masterdata.bean.ProductBean"%>
<%@page import="masterdata.bean.SupplierBean"%>
<%@page import="masterdata.dao.ProductDAO"%>
<%@page import="masterdata.dao.SupplierDAO"%>
<%@page import="user.bean.SupplyManagerBean"%>
<%@page import="user.dao.SupplyManagerDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%
request.setCharacterEncoding("UTF-8");

String msg = null;
String url = null;
String contextPath = request.getContextPath();
String loginUserId = (String) session.getAttribute("user_id");
boolean isAdmin = false;
boolean isSupplier = false;

// 로그인과 현재 권한을 확인한 뒤 상품 저장 요청만 처리
if (loginUserId == null || loginUserId.isBlank()) {
    msg = "로그인이 필요합니다.";
    url = contextPath + "/user/login.jsp";
} else {
    isAdmin = AuthCheck.hasPermission(loginUserId, 1);
    isSupplier = !isAdmin && AuthCheck.hasPermission(loginUserId, 2);

    if (!isAdmin && !isSupplier) {
        msg = "관리자 또는 공급업체 담당자만 상품을 저장할 수 있습니다.";
        url = contextPath + "/common/dashboard.jsp";
    } else if (!"POST".equals(request.getMethod())) {
        msg = "상품 화면에서 다시 시도해 주세요.";
        url = contextPath + "/common/dashboard.jsp";
    }
}

// 검사를 통과한 요청만 입력값을 읽고 DAO를 호출
if (msg == null) {
    String mode = request.getParameter("mode");

    String product_name = request.getParameter("product_name");
    String brand = request.getParameter("brand");
    String model_code = request.getParameter("model_code");
    String shoe_size = request.getParameter("shoe_size");
    String color = request.getParameter("color");
    String sku_code = request.getParameter("sku_code");
    String supply_price = request.getParameter("supply_price");
    String description = request.getParameter("description");

    String product_id = request.getParameter("product_id");
    String supply_id = request.getParameter("supply_id");

    if(mode == null ||
       (!mode.equals("insert") && !mode.equals("update"))) {
        msg = "잘못된 요청입니다.";
    } else {

        if(product_name == null || product_name.trim().equals("") ||
           brand == null || brand.trim().equals("") ||
           model_code == null || model_code.trim().equals("") ||
           shoe_size == null || shoe_size.trim().equals("") ||
           color == null || color.trim().equals("") ||
           sku_code == null || sku_code.trim().equals("")) {

            msg = "필수 상품 정보를 입력해 주세요.";

        } else {

            product_name = product_name.trim();
            brand = brand.trim();
            model_code = model_code.trim();
            shoe_size = shoe_size.trim();
            color = color.trim();
            sku_code = sku_code.trim();

            if(product_name.length() > 300 ||
               brand.length() > 180 ||
               model_code.length() > 50 ||
               color.length() > 150 ||
               sku_code.length() > 60 ||
               (description != null && description.length() > 1500)) {

                msg = "입력한 상품 정보의 글자 수가 너무 깁니다.";

            } else {

                try {
                    double shoeSize = 0;
                    Long supplyPrice = null;

                    // DB에 저장할 사이즈는 정수 또는 소수점 한 자리까지 허용
                    if (!shoe_size.matches("[0-9]+(\\.[0-9])?")) {
                        msg = "신발 사이즈는 정수 또는 소수점 한 자리로 입력해 주세요.";
                    } else {
                        shoeSize = Double.parseDouble(shoe_size);
                        if (shoeSize <= 0 || shoeSize > 9999.9) {
                            msg = "올바른 신발 사이즈를 입력해 주세요.";
                        }
                    }

                    if (msg == null && supply_price != null && !supply_price.trim().equals("")) {
                        supplyPrice = Long.parseLong(supply_price.trim());
                        if(supplyPrice < 0 || supplyPrice > 999999999999L) {
                            msg = "올바른 공급가격을 입력해 주세요.";
                        }
                    }
                    long productId = 0;
                    long supplyId = 0;

                    if(msg == null && mode.equals("update")) {

                        if(product_id == null || product_id.trim().equals("")) {
                            msg = "수정할 상품 번호가 없습니다.";
                        } else {
                            productId = Long.parseLong(product_id);

                            if(productId <= 0) {
                                msg = "올바르지 않은 상품 번호입니다.";
                            }
                        }
                    }
                    if(msg == null) {

                        if(mode.equals("insert") && isAdmin) {

                            if(supply_id == null || supply_id.trim().equals("")) {
                                msg = "공급업체를 선택해 주세요.";
                            } else {
                                supplyId = Long.parseLong(supply_id);

                                if(supplyId <= 0) {
                                    msg = "올바르지 않은 공급업체입니다.";
                                }
                            }
                        } else if(isSupplier) {
                            SupplyManagerBean smb =
                                SupplyManagerDAO.getInstance()
                                .getSupplyManager(loginUserId);
                            if(smb == null) {
                                msg = "등록된 공급업체 소속 정보를 찾을 수 없습니다.";
                            } else {
                                supplyId = smb.getSupply_id();
                            }
                        }
                    }
                    if(msg == null && supplyId > 0) {

                        SupplierBean sb =
                            SupplierDAO.getInstance().getSupplier(supplyId);

                        if(sb == null || !"ACTIVE".equals(sb.getStatus())) {
                            msg = "활성 상태의 공급업체만 상품을 등록할 수 있습니다.";
                        }
                    }
                    if(msg == null) {

                        ProductBean pb = new ProductBean();

                        pb.setProduct_id(productId);
                        pb.setSupply_id(supplyId);
                        pb.setProduct_name(product_name);
                        pb.setBrand(brand);
                        pb.setModel_code(model_code);
                        pb.setShoe_size(shoeSize);
                        pb.setColor(color);
                        pb.setSku_code(sku_code);
                        pb.setSupply_price(supplyPrice);
                        pb.setDescription(description == null ||
                            description.trim().equals("") ? null : description.trim());

                        int cnt = -1;

                        ProductDAO pdao = ProductDAO.getInstance();

                        if(mode.equals("insert")) {
                            pb.setStatus("Y");
                            cnt = pdao.insertProduct(pb, loginUserId);
                        } else {
                            cnt = pdao.updateProduct(pb, loginUserId);
                        }
                        if(cnt == 1) {
                            // 상품 목록이 연결되기 전까지 저장 후 메인으로 이동
                            url = contextPath + "/common/dashboard.jsp";

                            if(mode.equals("insert")) {
                                msg = "상품 등록에 성공했습니다.";
                            } else {
                                msg = "상품 수정에 성공했습니다.";
                            }
                        } else if(cnt == 0) {
                            msg = "수정할 상품이 없거나 이미 비활성화된 상품입니다.";
                        } else if(cnt == -2) {
                            msg = "해당 상품을 처리할 권한이 없습니다.";
                        } else if(cnt == -3) {
                            msg = "이미 사용 중인 SKU 코드입니다.";
                        } else if(cnt == -4) {
                            msg = "동일한 브랜드, 모델, 사이즈, 색상의 상품이 이미 존재합니다.";
                        } else if(cnt == -5) {
                            msg = "해당 공급업체는 현재 활성 상태가 아닙니다.";
                        } else if(cnt == -6) {
                            msg = "거래 이력이 있는 상품의 주요 정보는 변경할 수 없습니다.";
                        } else {
                            msg = "상품 처리 중 오류가 발생했습니다.";
                        }
                    }
                } catch(NumberFormatException e) {
                    msg = "사이즈, 가격 또는 상품 번호를 숫자로 올바르게 입력해 주세요.";
                }
            }
        }
    }
}
%>

<script type="text/javascript">
    alert("<%=msg%>");
<% if (url != null) { %>
    location.href = "<%=url%>";
<% } else { %>
    history.back();
<% } %>
</script>
