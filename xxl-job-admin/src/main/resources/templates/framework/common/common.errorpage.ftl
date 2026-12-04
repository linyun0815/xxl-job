<!DOCTYPE html>
<html>
<head>
	<#import "./common.macro.ftl" as netCommon>

	<meta charset="UTF-8">
	<title>Error</title>
	<link rel="stylesheet" href="${request.contextPath}/static/plugins/element-plus/index.css?v=2.14.9">
	<link rel="stylesheet" href="${request.contextPath}/static/framework/admin.widget.css">

</head>
<body>

	<div class="el-container xxl-page">
		<main class="el-main" style="justify-content: center;">
			<div class="el-row is-justify-center xxl-gutter">
				<div class="el-col el-col-xs-24 el-col-sm-16 el-col-md-12">
					<div class="el-card is-always-shadow">
						<div class="el-card__header" style="color: var(--el-color-danger); font-size: var(--el-font-size-medium); font-weight: 600;">System Error</div>
						<div class="el-card__body">
							<p style="margin: 0 0 20px; color: var(--el-text-color-regular); word-break: break-word;"><#if exceptionMsg?exists>${exceptionMsg}<#else>Unknown Error.</#if></p>
							<a href="javascript:window.location.href='${request.contextPath}/'" id="go_back" class="el-button el-button--primary" >Back</a>
						</div>
					</div>
				</div>
			</div>
		</main>
	</div>

<!-- 3-script start -->
<script src="${request.contextPath}/static/adminlte/bower_components/jquery/jquery.min.js"></script>
<script src="${request.contextPath}/static/framework/admin.util.js"></script>
<script>
	$(function() {
		if (isOpenWithTab()) {
			$('#go_back').hide();
		}
	});
</script>
<!-- 3-script end -->

</body>
</html>
