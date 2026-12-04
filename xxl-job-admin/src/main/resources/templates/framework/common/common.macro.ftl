<#-- import: style -->
<#macro commonStyle>

<#-- i18n -->
<#global I18n = I18nUtil.getMultString()?eval />
<#-- title、favicon、meta -->
<title>${I18n.admin_name_full}</title>
<link rel="icon" href="${request.contextPath}/static/favicon.ico" />
<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge">
<meta content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no" name="viewport">
<#-- element plus：布局体系与设计令牌 -->
<link rel="stylesheet" href="${request.contextPath}/static/plugins/element-plus/index.css?v=2.14.9">
<#-- bootstrap：modal / dropdown / table 等 jQuery 插件依赖 -->
<link rel="stylesheet" href="${request.contextPath}/static/adminlte/bower_components/bootstrap/css/bootstrap.min.css">
<link rel="stylesheet" href="${request.contextPath}/static/adminlte/bower_components/font-awesome/css/font-awesome.min.css">
<link rel="stylesheet" href="${request.contextPath}/static/plugins/nprogress/nprogress.css">
<link rel="stylesheet" href="${request.contextPath}/static/framework/admin.dialog.css?v=${I18n.admin_static_version}">
<#-- 页面画布与第三方组件适配 -->
<link rel="stylesheet" href="${request.contextPath}/static/framework/admin.widget.css?v=${I18n.admin_static_version}">

</#macro>

<#-- import: script -->
<#macro commonScript>

<script src="${request.contextPath}/static/adminlte/bower_components/jquery/jquery.min.js"></script>
<script src="${request.contextPath}/static/adminlte/bower_components/bootstrap/js/bootstrap.min.js"></script>
<script src="${request.contextPath}/static/plugins/jquery/jquery.validate.min.js"></script>
<script src="${request.contextPath}/static/plugins/layer/layer.js"></script>
<script src="${request.contextPath}/static/plugins/nprogress/nprogress.js"></script>
<script src="${request.contextPath}/static/plugins/fullscreen/jquery.fullscreen.js"></script>
<script src="${request.contextPath}/static/framework/admin.dialog.js?v=${I18n.admin_static_version}"></script>
<script>
	// init page param
	var base_url = '${request.contextPath}';
	var I18n = ${I18nUtil.getMultString()};
</script>

</#macro>
