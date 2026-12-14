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
        var links = sideMenu.querySelectorAll("a[href]");

        for (var i = 0; i < links.length; i++) {
            var link = links[i];
            var linkUrl = new URL(link.href, currentUrl);
            var prefix = link.getAttribute("data-nav-prefix");
            var isCurrent = currentPath === linkUrl.pathname
                    || (prefix !== null && currentPath.indexOf(prefix) === 0);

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
