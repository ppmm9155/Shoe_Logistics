// 공통 화면 동작: 현재 메뉴 표시와 작은 화면의 메뉴 열기·닫기
(function () {
    "use strict";

    function initLayout() {
        var sideMenu = document.getElementById("sideMenu");
        var menuToggle = document.getElementById("menuToggle");

        if (!sideMenu) {
            return;
        }

        var currentUrl = new URL(window.location.href);
        var currentPath = currentUrl.pathname;
        var isOrderList = currentPath.endsWith("/purchase/orderList.jsp");
        var scheduleView = currentUrl.searchParams.get("view") === "schedule";
        var links = sideMenu.querySelectorAll("a[href]");

        for (var i = 0; i < links.length; i++) {
            var link = links[i];
            var linkUrl = new URL(link.href, currentUrl);
            var prefix = link.getAttribute("data-nav-prefix");
            var isCurrent = currentPath === linkUrl.pathname
                    || (prefix !== null && currentPath.indexOf(prefix) === 0);

            // 발주 목록과 납품 일정은 같은 주소 경로를 사용한다.
            if(isOrderList && currentPath === linkUrl.pathname) {
                var scheduleLink = linkUrl.searchParams.get("view") === "schedule";
                isCurrent = scheduleView === scheduleLink;
            }

            link.classList.toggle("on", isCurrent);
            if (isCurrent) {
                link.setAttribute("aria-current", "page");
            } else {
                link.removeAttribute("aria-current");
            }
        }

        if (!menuToggle) {
            return;
        }

        document.documentElement.classList.add("js-enabled");

        menuToggle.addEventListener("click", function () {
            var isOpen = sideMenu.classList.toggle("is-open");
            menuToggle.setAttribute("aria-expanded", String(isOpen));
        });

        document.addEventListener("keydown", function (event) {
            if (event.key === "Escape" && sideMenu.classList.contains("is-open")) {
                sideMenu.classList.remove("is-open");
                menuToggle.setAttribute("aria-expanded", "false");
                menuToggle.focus();
            }
        });
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", initLayout);
    } else {
        initLayout();
    }
}());
