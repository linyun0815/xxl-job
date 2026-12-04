<!DOCTYPE html>
<html>
<head>
	<#-- import macro -->
	<#import "../framework/common/common.macro.ftl" as netCommon>

	<!-- 1-style start -->
	<@netCommon.commonStyle />
	<link rel="stylesheet" href="${request.contextPath}/static/framework/admin.shell.css?v=${I18n.admin_static_version}">
	<link rel="stylesheet" href="${request.contextPath}/static/plugins/codemirror/lib/codemirror.css">
	<link rel="stylesheet" href="${request.contextPath}/static/plugins/codemirror/addon/hint/show-hint.css">
	<title>${I18n.admin_name}</title>
	<!-- 1-style end -->

</head>
<body class="skin-blue">
<div class="el-container is-vertical xxl-app">

	<!-- 2-header start -->
	<header class="el-header xxl-header">

		<#-- icon -->
		<span class="xxl-header__brand">
			<span class="el-avatar" style="--el-avatar-size: 28px; --el-avatar-bg-color: var(--el-color-primary); --el-avatar-text-size: 12px;">IDE</span>
			<span>WebIDE</span>
		</span>

		<#-- job info -->
		<span class="xxl-header__title">
			${I18n.jobinfo_job}：${jobInfo.name} ｜<#list GlueTypeEnum as item><#if item == jobInfo.glueType>${item.desc}</#if></#list>
		</span>

		<#-- right nav -->
		<div class="xxl-header__right">
			<div class="dropdown">
				<button type="button" class="el-button el-button--small dropdown-toggle" data-toggle="dropdown" aria-expanded="false">
					${I18n.jobinfo_glue_rollback} <i class="fa fa-caret-down"></i>
				</button>
				<ul class="dropdown-menu dropdown-menu-right" role="menu">
					<li <#if jobLogGlues?exists && jobLogGlues?size gt 0 >style="display: none;"</#if> >
						<a href="javascript:;" class="source_version" version="version_now" glueType="${jobInfo.glueType}" >
							<#list GlueTypeEnum as item><#if item == jobInfo.glueType>${item.desc}</#if></#list>： ${jobInfo.glueRemark}
						</a>
					</li>
					<textarea id="version_now" style="display:none;" >${jobInfo.glueSource}</textarea>
					<#if jobLogGlues?exists && jobLogGlues?size gt 0 >
						<#list jobLogGlues as glue>
							<li>
								<a href="javascript:;" class="source_version" version="version_${glue.id}" glueType="${glue.glueType}" >
									${glue.addTime?string["yyyy-MM-dd HH:mm:ss"]}： ${glue.glueRemark}
								</a>
							</li>
							<textarea id="version_${glue.id}" style="display:none;" >${glue.glueSource}</textarea>
						</#list>
					</#if>
				</ul>
			</div>

			<button type="button" class="el-button el-button--primary el-button--small" id="save" >
				<i class="fa fa-fw fa-save" ></i>
				${I18n.system_save}
			</button>
			<button type="button" class="el-button el-button--small" onclick="window.close();" >
				<i class="fa fa-fw fa-close" ></i>
				${I18n.system_close}
			</button>
		</div>

	</header>
	<!-- 2-header end -->

	<!-- 3-content start -->
	<main class="el-main xxl-main" id="ideWindow" >
	</main>

	<!-- 保存.模态框 -->
	<div class="modal fade" id="saveModal" tabindex="-1" role="dialog"  aria-hidden="true">
		<div class="modal-dialog ">
			<div class="modal-content">
				<div class="modal-header">
					<h4 class="modal-title" ><i class="fa fa-fw fa-save"></i>${I18n.system_save}</h4>
				</div>
				<div class="modal-body">
					<div class="form-horizontal form" role="form" >
						<div class="el-row xxl-gutter form-group">
							<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.jobinfo_glue_remark}<font color="red">*</font></label>
							<div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" id="glueRemark" placeholder="${I18n.system_please_input}${I18n.jobinfo_glue_remark}" maxlength="64" ></div>
						</div>
						<div class="el-divider el-divider--horizontal"></div>
						<div class="xxl-toolbar" style="justify-content: center;" >
							<button type="button" class="el-button el-button--primary ok" >${I18n.system_save}</button>
							<button type="button" class="el-button" data-dismiss="modal">${I18n.system_cancel}</button>
						</div>
					</div>
				</div>
			</div>
		</div>
	</div>
	<!-- 3-content end -->

	<!-- 4-footer start -->
	<footer class="el-footer xxl-footer">
		<span>Powered by <b>XXL-JOB</b> ${I18n.admin_version}</span>
	</footer>
	<!-- 4-footer end -->

</div>

<!-- 5-script start -->
<#-- glueModel -->
<#assign glueTypeModeSrc = "${request.contextPath}/static/plugins/codemirror/mode/clike/clike.js" />
<#assign glueTypeIdeMode = "text/x-java" />

<#if jobInfo.glueType == "GLUE_GROOVY" >
	<#assign glueTypeModeSrc = "${request.contextPath}/static/plugins/codemirror/mode/clike/clike.js" />
	<#assign glueTypeIdeMode = "text/x-java" />
<#elseif jobInfo.glueType == "GLUE_SHELL" >
	<#assign glueTypeModeSrc = "${request.contextPath}/static/plugins/codemirror/mode/shell/shell.js" />
	<#assign glueTypeIdeMode = "text/x-sh" />
<#elseif jobInfo.glueType == "GLUE_PYTHON" >
	<#assign glueTypeModeSrc = "${request.contextPath}/static/plugins/codemirror/mode/python/python.js" />
	<#assign glueTypeIdeMode = "text/x-python" />
<#elseif jobInfo.glueType == "GLUE_PYTHON2" >
	<#assign glueTypeModeSrc = "${request.contextPath}/static/plugins/codemirror/mode/python/python.js" />
	<#assign glueTypeIdeMode = "text/x-python" />
<#elseif jobInfo.glueType == "GLUE_PHP" >
	<#assign glueTypeModeSrc = "${request.contextPath}/static/plugins/codemirror/mode/php/php.js" />
	<#assign glueTypeIdeMode = "text/x-php" />
	<#assign glueTypeModeSrc02 = "${request.contextPath}/static/plugins/codemirror/mode/clike/clike.js" />
<#elseif jobInfo.glueType == "GLUE_NODEJS" >
	<#assign glueTypeModeSrc = "${request.contextPath}/static/plugins/codemirror/mode/javascript/javascript.js" />
	<#assign glueTypeIdeMode = "text/javascript" />
<#elseif jobInfo.glueType == "GLUE_POWERSHELL" >
	<#assign glueTypeModeSrc = "${request.contextPath}/static/plugins/codemirror/mode/powershell/powershell.js" />
	<#assign glueTypeIdeMode = "powershell" />
</#if>

<#-- script -->
<@netCommon.commonScript />
<script src="${request.contextPath}/static/framework/admin.setting.js?v=${I18n.admin_static_version}"></script>
<#-- glue ide -->
<script src="${request.contextPath}/static/plugins/codemirror/lib/codemirror.js"></script>
<script src="${glueTypeModeSrc}"></script>
<#if glueTypeModeSrc02?exists>
	<script src="${glueTypeModeSrc02}"></script>
</#if>
<script src="${request.contextPath}/static/plugins/codemirror/addon/hint/show-hint.js"></script>
<script src="${request.contextPath}/static/plugins/codemirror/addon/hint/anyword-hint.js"></script>
<script>
	$(function() {
		// init param
		var id = '${jobInfo.id}';
		var ideMode = '${glueTypeIdeMode}';

		/**
		 * init code editor
 		 */
		var codeEditor;
		function initIde(glueSource) {
			if (codeEditor == null) {
				codeEditor = CodeMirror(document.getElementById("ideWindow"), {
					mode : ideMode,
					lineNumbers : true,
					matchBrackets : true,
					value: glueSource
				});
			} else {
				codeEditor.setValue(glueSource);
			}
		}
		initIde($("#version_now").val());

		// code change
		$(".source_version").click(function(){
			var sourceId = $(this).attr('version');
			var temp = $( "#" + sourceId ).val();

			//codeEditor.setValue('');
			initIde(temp);
		});

		// code source save
		$("#save").click(function() {
			$('#saveModal').modal({backdrop: false, keyboard: false}).modal('show');
		});
		$("#saveModal .ok").click(function() {

			var glueSource = codeEditor.getValue();
			var glueRemark = $("#glueRemark").val();

			if (!glueRemark) {
				layer.open({
					title: I18n.system_tips,
					btn: [ I18n.system_ok],
					content: I18n.system_please_input + I18n.jobinfo_glue_remark ,
					icon: '2'
				});
				return;
			}
			if (glueRemark.length <4 || glueRemark.length > 100) {
				layer.open({
					title: I18n.system_tips ,
					btn: [ I18n.system_ok ],
					content: I18n.system_length_limit + ' [4-100]' ,
					icon: '2'
				});
				return;
			}

			$.ajax({
				type : 'POST',
				url : base_url + '/jobcode/save',
				data : {
					'id' : id,
					'glueSource' : glueSource,
					'glueRemark' : glueRemark
				},
				dataType : "json",
				success : function(data){
					if (data.code == 200) {
						layer.open({
							title: I18n.system_tips,
							btn: [ I18n.system_ok ],
							content: (I18n.system_save + I18n.system_success) ,
							icon: '1',
							end: function(layero, index){
								//$(window).unbind('beforeunload');
								window.location.reload();
							}
						});
					} else {
						layer.open({
							title: I18n.system_tips,
							btn: [ I18n.system_ok ],
							content: (data.msg || (I18n.system_save + I18n.system_fail) ),
							icon: '2'
						});
					}
				}
			});

		});

	});
</script>
<!-- 5-script end -->

</body>
</html>
