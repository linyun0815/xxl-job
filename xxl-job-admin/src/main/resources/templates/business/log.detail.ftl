<!DOCTYPE html>
<html>
<head>
	<#-- import macro -->
	<#import "../framework/common/common.macro.ftl" as netCommon>

	<!-- 1-style start -->
	<@netCommon.commonStyle />
	<link rel="stylesheet" href="${request.contextPath}/static/framework/admin.shell.css?v=${I18n.admin_static_version}">
	<!-- 1-style end -->

</head>
<body class="skin-blue">
<div class="el-container is-vertical">

	<!-- 2-header start -->
	<header class="el-header xxl-header">

		<#-- icon -->
		<span class="xxl-header__brand">
			<span class="el-avatar" style="--el-avatar-size: 28px; --el-avatar-bg-color: var(--el-color-primary); --el-avatar-text-size: 12px;">LOG</span>
			<span>${I18n.joblog_rolling_log} Console</span>
		</span>

		<#-- job info -->
		<span class="xxl-header__title">
			${I18n.jobinfo_job}：${jobInfo.name}
		</span>

		<#-- right nav -->
		<div class="xxl-header__right">
			<button type="button" class="el-button el-button--small" onclick="window.location.reload();" >
				<i class="fa fa-fw fa-refresh" ></i>
				${I18n.joblog_rolling_log_refresh}
			</button>
			<button type="button" class="el-button el-button--small" onclick="window.close();" >
				<i class="fa fa-fw fa-close" ></i>
				${I18n.system_close}
			</button>
		</div>

	</header>
	<!-- 2-header end -->

	<!-- 3-content start -->
	<main class="el-main">
		<!-- rolling log -->
		<pre class="xxl-console" style="position:relative;" >
			<div id="logConsole"></div>
			<li class="fa fa-refresh fa-spin" style="font-size: 20px;float: left;" id="logConsoleRunning" ></li>
		</pre>
	</main>
	<!-- 3-content end -->

	<!-- 4-footer start -->
	<footer class="el-footer xxl-footer">
		<span>Powered by <b>XXL-JOB</b> ${I18n.admin_version}</span>
	</footer>
	<!-- 4-footer end -->

</div>

<!-- 5-script start -->
<@netCommon.commonScript />
<script src="${request.contextPath}/static/framework/admin.setting.js?v=${I18n.admin_static_version}"></script>
<script>
	$(function() {

		// init param
		var triggerCode = '${triggerCode}';
		var handleCode = '${handleCode}';
		var logId = '${logId}';

		// trigger fail and not handle
        if (triggerCode != 200 && handleCode == 0) {
			$('#logConsoleRunning').hide();
			$('#logConsole').append('<span style="color: red;">['+ I18n.joblog_rolling_log_triggerfail +']</span>');
			return;
		}

		/**
		 * pull log
		 */
		var fromLineNum = 1;    // [from, to], start as 1
		var pullFailCount = 0;
		function pullLog() {
            // limit max pull-fail count, max=20
			if (pullFailCount++ > 20) {
				logRunStop('<span style="color: red;">['+ I18n.joblog_rolling_log_failoften +']</span>');
				return;
			}

			// load
			console.log("pullLog, fromLineNum:" + fromLineNum);
			$.ajax({
				type : 'POST',
				async: false,   // sync, make log ordered
				url : base_url + '/joblog/logDetailCat',
				data : {
					"logId":logId,
					"fromLineNum":fromLineNum
				},
				dataType : "json",
				success : function(data){

					if (data.code == 200) {
                        // pull fail
						if (!data.data) {
							console.log('pullLog fail');
							return;
						}
						if (fromLineNum != data.data.fromLineNum) {
							console.log('pullLog fromLineNum not match');
							return;
						}
                        // pull to end
						if (fromLineNum > data.data.toLineNum ) {
							console.log('pullLog already line-end');

							// valid end
							if (data.data.end) {
								logRunStop('<br><span style="color: green;">[Rolling Log End]</span>');
								return;
							}
							return;
						}

						// append content
						fromLineNum = data.data.toLineNum + 1;
						$('#logConsole').append(data.data.logContent);
						pullFailCount = 0;

						// scroll to bottom
						scrollTo(0, document.body.scrollHeight);        // $('#logConsolePre').scrollTop( document.body.scrollHeight + 300 );

					} else {
                        // pull fail
						console.log('pullLog fail:'+data.msg);
                        $('#logConsole').append('<span style="color: red;">[Rolling Log Error]: '+ data.msg +'</span>');
					}
				}
			});
		}

		// pull first page
		pullLog();

		// if handle already callback, stop cycle pull
		if (handleCode > 0) {
			logRunStop('<br><span style="color: green;">[Rolling Log Finish]</span>');
			return;
		}

		/**
		 * cycle pull, until end
		 */
		var logRun = setInterval(function () {
			pullLog()
		}, 3000);
		function logRunStop(content){
			$('#logConsoleRunning').hide();
			logRun = window.clearInterval(logRun);
			$('#logConsole').append(content);
		}

	});
</script>
<!-- 5-script end -->

</body>
</html>
