<!DOCTYPE html>
<html>
<head>
	<#-- import macro -->
	<#import "../framework/common/common.macro.ftl" as netCommon>

	<!-- 1-style start -->
	<@netCommon.commonStyle />
	<link rel="stylesheet" href="${request.contextPath}/static/plugins/bootstrap-table/bootstrap-table.min.css">
	<!-- 1-style end -->

</head>
<body>
<div class="el-container xxl-page">
	<main class="el-main">

		<!-- 2-content start -->

		<#-- 查询区域 -->
		<div class="el-card is-always-shadow">
			<div class="el-card__body">
				<div class="el-row xxl-gutter" id="data_filter" >

					<div class="el-col el-col-xs-24 el-col-sm-12 el-col-md-6">
						<div class="el-form-item">
							<label class="el-form-item__label" for="role">${I18n.user_role}</label>
							<div class="el-form-item__content">
								<select class="form-control" id="role" >
									<option value="-1" >${I18n.system_all}</option>
									<option value="1" >${I18n.user_role_admin}</option>
									<option value="0" >${I18n.user_role_normal}</option>
								</select>
							</div>
						</div>
					</div>
					<div class="el-col el-col-xs-24 el-col-sm-12 el-col-md-6">
						<div class="el-form-item">
							<label class="el-form-item__label" for="username">${I18n.user_username}</label>
							<div class="el-form-item__content">
								<div class="el-input">
									<div class="el-input__wrapper">
										<input type="text" class="el-input__inner" id="username" autocomplete="on" >
									</div>
								</div>
							</div>
						</div>
					</div>

					<div class="el-col el-col-xs-24 el-col-sm-24 el-col-md-12">
						<div class="el-form-item">
							<div class="el-form-item__content xxl-toolbar">
								<button class="el-button el-button--primary searchBtn" type="button" >${I18n.system_search}</button>
								<button class="el-button resetBtn" type="button" >${I18n.system_reset}</button>
							</div>
						</div>
					</div>
				</div>
			</div>
		</div>

		<#-- 数据表格区域 -->
		<div class="el-card is-always-shadow">
			<div class="el-card__header xxl-toolbar" id="data_operation" >
				<button class="el-button el-button--primary el-button--small add" type="button"><i class="fa fa-plus" ></i>${I18n.system_opt_add}</button>
				<button class="el-button el-button--warning el-button--small selectOnlyOne update" type="button"><i class="fa fa-edit"></i>${I18n.system_opt_edit}</button>
				<button class="el-button el-button--danger el-button--small selectAny delete" type="button"><i class="fa fa-remove "></i>${I18n.system_opt_del}</button>
			</div>
			<div class="el-card__body" >
				<table id="data_list" class="table table-striped" width="100%" >
					<thead></thead>
					<tbody></tbody>
					<tfoot></tfoot>
				</table>
			</div>
		</div>

		<!-- 新增.模态框 -->
		<div class="modal fade" id="addModal" tabindex="-1" role="dialog"  aria-hidden="true">
			<div class="modal-dialog">
				<div class="modal-content">
					<div class="modal-header">
						<h4 class="modal-title" >${I18n.system_opt_add} ${I18n.user_name}</h4>
					</div>
					<div class="modal-body">
						<form class="form-horizontal form" role="form" >
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.user_username}<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" name="username" placeholder="${I18n.system_please_input}${I18n.user_username}" maxlength="20" ></div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.user_password}<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" name="password" placeholder="${I18n.system_please_input}${I18n.user_password}" maxlength="20" ></div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.user_role}<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18">
									<input type="radio" name="role" value="0" checked />${I18n.user_role_normal}
									&nbsp;&nbsp;&nbsp;&nbsp;
									<input type="radio" name="role" value="1" />${I18n.user_role_admin}
								</div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.user_permission}<font color="black">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18">
									<#if groupList?exists && groupList?size gt 0>
										<#list groupList as item>
											<input type="checkbox" name="permission" value="${item.id}" />&nbsp;&nbsp;${item.name}：${item.appname}
											<br>
										</#list>
									</#if>
								</div>
							</div>

							<div class="el-divider el-divider--horizontal"></div>
							<div class="xxl-toolbar" style="justify-content: center;" >
								<button type="submit" class="el-button el-button--primary"  >${I18n.system_save}</button>
								<button type="button" class="el-button" data-dismiss="modal">${I18n.system_cancel}</button>
							</div>

						</form>
					</div>
				</div>
			</div>
		</div>

		<!-- 更新.模态框 -->
		<div class="modal fade" id="updateModal" tabindex="-1" role="dialog"  aria-hidden="true">
			<div class="modal-dialog">
				<div class="modal-content">
					<div class="modal-header">
						<h4 class="modal-title" >${I18n.system_opt_edit} ${I18n.user_name}</h4>
					</div>
					<div class="modal-body">
						<form class="form-horizontal form" role="form" >
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.user_username}<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" name="username" placeholder="${I18n.system_please_input}${I18n.user_username}" maxlength="20" readonly ></div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.user_password}<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" name="password" placeholder="${I18n.user_password_update_placeholder}" maxlength="20" ></div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.user_role}<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18">
									<input type="radio" name="role" value="0" />${I18n.user_role_normal}
									&nbsp;&nbsp;&nbsp;&nbsp;
									<input type="radio" name="role" value="1" />${I18n.user_role_admin}
								</div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.user_permission}<font color="black">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18">
									<#if groupList?exists && groupList?size gt 0>
										<#list groupList as item>
											<input type="checkbox" name="permission" value="${item.id}" />${item.name}(${item.appname})<br>
										</#list>
									</#if>
								</div>
							</div>

							<div class="el-divider el-divider--horizontal"></div>
							<div class="xxl-toolbar" style="justify-content: center;" >
								<button type="submit" class="el-button el-button--primary"  >${I18n.system_save}</button>
								<button type="button" class="el-button" data-dismiss="modal">${I18n.system_cancel}</button>
								<input type="hidden" name="id" >
							</div>

						</form>
					</div>
				</div>
			</div>
		</div>

		<!-- 2-content end -->

	</main>
</div>

<!-- 3-script start -->
<@netCommon.commonScript />
<script src="${request.contextPath}/static/plugins/bootstrap-table/bootstrap-table.min.js"></script>
<script src="${request.contextPath}/static/plugins/bootstrap-table/locale/<#if I18n.admin_i18n?? && I18n.admin_i18n == 'en'>bootstrap-table-en-US.min.js<#else>bootstrap-table-zh-CN.min.js</#if>"></script>
<#-- admin table -->
<script src="${request.contextPath}/static/framework/admin.table.js?v=${I18n.admin_static_version}"></script>
<script>
	$(function() {

		/**
		 * init table
		 */
		$.adminTable.initTable({
			table: '#data_list',
			url: base_url + "/user/pageList",
			queryParams: function (params) {
				var obj = {};
				obj.username = $('#username').val();
				obj.role = $('#role').val();
				obj.offset = params.offset;
				obj.pagesize = params.limit;
				return obj;
			},
			columns:[
				{
					checkbox: true,
					field: 'state',
					width: '5',
					widthUnit: '%',
					align: 'center',
					valign: 'middle'
				},{
					title: I18n.user_username,
					field: 'username',
					width: '20',
					widthUnit: '%',
					align: 'left'
				},{
					title: I18n.user_password,
					field: 'password',
					width: '20',
					widthUnit: '%',
					align: 'left',
					formatter: function(value, row, index) {
						return '******';
					}
				},{
					title: I18n.user_role,
					field: 'role',
					width: '10',
					widthUnit: '%',
					formatter: function(value, row, index) {
						let result = value;
						$('#data_filter #role option').each(function(){
							if ( value+"" === $(this).val() ) {
								result = $(this).text();
							}
						});
						return result;
					}
				}
			]
		});

		/**
		 * init delete
		 */
		$.adminTable.initDelete({
			url: base_url + "/user/delete"
		});

		/**
		 * init add
		 */
		// add validator method
		jQuery.validator.addMethod("myValid01", function(value, element) {
			var length = value.length;
			var valid = /^[a-z][a-z0-9]*$/;
			return this.optional(element) || valid.test(value);
		}, I18n.user_username_valid );
		$.adminTable.initAdd( {
			url: base_url + "/user/insert",
			rules : {
				username : {
					required : true,
					rangelength:[4, 20],
					myValid01: true
				},
				password : {
					required : true,
					rangelength:[4, 20]
				}
			},
			messages : {
				username : {
					required : I18n.system_please_input + I18n.user_username,
					rangelength: I18n.system_length_limit + "[4-20]"
				},
				password : {
					required : I18n.system_please_input + I18n.user_password,
					rangelength: I18n.system_length_limit + "[4-20]"
				}
			},
			writeFormData: function() {
				$("#addModal .form input[name='role'][value='0']").change();
			},
			readFormData: function() {
				// request
				return $("#addModal .form").serializeArray();
			}
		});

		// add role
		$("#addModal .form input[name=role]").change(function () {
			var role = $(this).val();
			if (role == 1) {
				$("#addModal .form input[name=permission]").parents('.form-group').hide();
			} else {
				$("#addModal .form input[name=permission]").parents('.form-group').show();
			}
			$("#addModal .form input[name='permission']").prop("checked",false);
		});

		/**
		 * init update
		 */
		$.adminTable.initUpdate( {
			url: base_url + "/user/update",
			writeFormData: function(row) {

				// base data
				$("#updateModal .form input[name='id']").val( row.id );
				$("#updateModal .form input[name='username']").val( row.username );
				$("#updateModal .form input[name='password']").val( '' );
				$("#updateModal .form input[name='role'][value='"+ row.role +"']").click();
				var permissionArr = [];
				if (row.permission) {
					permissionArr = row.permission.split(",");
				}
				$("#updateModal .form input[name='permission']").each(function () {
					if($.inArray($(this).val(), permissionArr) > -1) {
						$(this).prop("checked",true);
					} else {
						$(this).prop("checked",false);
					}
				});

			},
			readFormData: function() {
				// request
				return $("#updateModal .form").serializeArray();
			}
		});

		// update role
		$("#updateModal .form input[name=role]").change(function () {
			var role = $(this).val();
			if (role == 1) {
				$("#updateModal .form input[name=permission]").parents('.form-group').hide();
			} else {
				$("#updateModal .form input[name=permission]").parents('.form-group').show();
			}
			$("#updateModal .form input[name='permission']").prop("checked",false);
		});

	});

</script>
<!-- 3-script end -->

</body>
</html>
