<!DOCTYPE html>
<html>
<head>
    <#-- import macro -->
    <#import "../common/common.macro.ftl" as netCommon>

    <!-- 1-style start -->
    <@netCommon.commonStyle />
    <link rel="stylesheet" href="${request.contextPath}/static/framework/admin.shell.css?v=${I18n.admin_static_version}">
    <!-- 1-style end -->

</head>
<body class="skin-blue">

<!-- Element Plus Container：Header + (Aside + Main) + Footer -->
<div class="el-container is-vertical xxl-app">

    <!-- 2-header start -->
    <header class="el-header xxl-header">
        <button type="button" class="el-button el-button--small is-circle sidebar-toggle" aria-label="Toggle navigation">
            <i class="fa fa-bars"></i>
        </button>

        <a class="xxl-header__brand" href="${request.contextPath}/">
            <span class="el-avatar" style="--el-avatar-size: 28px; --el-avatar-bg-color: var(--el-color-primary); --el-avatar-text-size: 12px;">XXL</span>
            <span>${I18n.admin_name}</span>
        </a>

        <div class="xxl-header__right">
            <#-- login user -->
            <div class="dropdown">
                <button type="button" class="el-button el-button--small dropdown-toggle" data-toggle="dropdown" aria-expanded="false">
                    <i class="fa fa-user"></i>
                    <span>${I18n.system_welcome}：${xxl_sso_user.userName!}</span>
                    <i class="fa fa-caret-down"></i>
                </button>
                <ul class="dropdown-menu dropdown-menu-right" role="menu">
                    <li id="updatePwd">
                        <a href="javascript:;"><i class="fa fa-key"></i> ${I18n.change_pwd}</a>
                    </li>
                    <li id="changeSkin">
                        <a href="javascript:;"><i class="fa fa-dashboard"></i> ${I18n.change_skin}</a>
                    </li>
                    <li id="logoutBtn">
                        <a href="javascript:;"><i class="fa fa-sign-out"></i> ${I18n.logout_btn}</a>
                    </li>
                </ul>
            </div>
        </div>
    </header>
    <!-- 2-header end -->

    <div class="el-container">

        <!-- 3-left start -->
        <aside class="el-aside xxl-aside">
            <nav class="xxl-nav">
                <div class="el-menu-item-group__title">${I18n.system_nav}</div>
                <#-- sidebar menu -->
                <ul class="el-menu sidebar-menu">
                    <#if resourceList?? && resourceList?size gt 0>
                        <@renderMenu resourceList />
                    </#if>
                </ul>
                <#-- render menu -->
                <#macro renderMenu resourceList >
                    <#list resourceList as resource>
                        <#if resource.type ==0>
                        <#-- catalog -->
                            <li class="el-sub-menu">
                                <div class="el-sub-menu__title">
                                    <i class="fa ${resource.icon}"></i>
                                    <span>${resource.name}</span>
                                    <i class="fa fa-angle-left el-sub-menu__icon-arrow"></i>
                                </div>
                                <ul class="el-menu el-menu--inline">
                                    <#if resource.children?? && resource.children?size gt 0>
                                        <@renderMenu resource.children />
                                    </#if>
                                </ul>
                            </li>
                        <#elseif resource.type ==1>
                        <#-- menu -->
                            <li class="el-menu-item">
                                <#-- url -->
                                <#assign resourceUrl = request.contextPath + resource.url />
                                <#if resource.url?starts_with("http") >
                                    <#assign resourceUrl = resource.url />
                                </#if>
                                <#-- menu -->
                                <a class="J_menuItem" href="${resourceUrl}">
                                    <i class="fa ${resource.icon}"></i>
                                    <span>${resource.name}</span>
                                </a>
                            </li>
                        </#if>
                    </#list>
                </#macro>
            </nav>
        </aside>
        <!-- 3-left end -->

        <!-- 4-right start -->
        <main class="el-main xxl-main">

            <!-- Tabs -->
            <div class="content-tabs">
                <!-- left -->
                <button type="button" class="roll-nav roll-left J_tabLeft"><i class="fa fa-backward"></i></button>

                <!-- Tab -->
                <nav class="page-tabs J_menuTabs">
                    <div class="page-tabs-content">
                        <#-- Tab content -->
                        <#-- <a href="javascript:;" class="active J_menuTab" data-id="' + tabSrc + '" title="'+ tabName +'" >' + tabNameShow + ' <i class="fa fa-times-circle"></i></a> -->
                    </div>
                </nav>

                <!-- right -->
                <button type="button" class="roll-nav roll-right J_tabRight"><i class="fa fa-forward"></i></button>
                <!-- opt -->
                <div class="btn-group roll-nav roll-right">
                    <button type="button" class="dropdown-toggle" data-toggle="dropdown">${I18n.tab_opt}<span class="caret"></span></button>
                    <ul role="menu" class="dropdown-menu dropdown-menu-right">
                        <li class="tabCloseCurrent"><a>${I18n.tab_close_current}</a></li>
                        <li class="J_tabCloseOther"><a>${I18n.tab_close_other}</a></li>
                        <li class="J_tabCloseAll"><a>${I18n.tab_close_all}</a></li>
                    </ul>
                </div>
                <!-- refresh -->
                <a href="#" class="roll-nav roll-right tabReload"><i class="fa fa-refresh"></i> ${I18n.tab_refresh}</a>
                <!-- fullscreen -->
                <a href="#" class="roll-nav roll-right fullscreen" id="fullScreen"><i class="fa fa-arrows-alt"></i></a>
            </div>

            <!-- Iframe Content -->
            <div class="J_mainContent" id="content-main">
                <#-- Iframe content -->
                <#-- <iframe class="J_iframe" width="100%" height="100%" src="' + tabSrc + '" frameborder="0" data-id="' + tabSrc + '" seamless></iframe> -->
            </div>

        </main>
        <!-- 4-right end -->

    </div>

    <!-- 5-footer start -->
    <footer class="el-footer xxl-footer">
        <span>Powered by <b>XXL-JOB</b> ${I18n.admin_version}</span>
    </footer>
    <!-- 5-footer end -->

</div>

<!-- 6-script start -->
<@netCommon.commonScript />
<script src="${request.contextPath}/static/framework/admin.tab.js?v=${I18n.admin_static_version}"></script>
<script src="${request.contextPath}/static/framework/admin.setting.js?v=${I18n.admin_static_version}"></script>
<script>
    $(function () {
        // init admin tab
        $.adminTab.initTab();
    });
</script>
<!-- 6-script end -->

</body>
</html>
