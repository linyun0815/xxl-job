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
							<label class="el-form-item__label" for="appname">AppName</label>
							<div class="el-form-item__content">
								<div class="el-input">
									<div class="el-input__wrapper">
										<input type="text" class="el-input__inner" id="appname" placeholder="${I18n.system_please_input}AppName" >
									</div>
								</div>
							</div>
						</div>
					</div>
					<div class="el-col el-col-xs-24 el-col-sm-12 el-col-md-6">
						<div class="el-form-item">
							<label class="el-form-item__label" for="name">${I18n.jobgroup_field_title}</label>
							<div class="el-form-item__content">
								<div class="el-input">
									<div class="el-input__wrapper">
										<input type="text" class="el-input__inner" id="name" placeholder="${I18n.jobgroup_field_title}" >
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
				<button class="el-button el-button--danger el-button--small selectOnlyOne delete" type="button"><i class="fa fa-remove "></i>${I18n.system_opt_del}</button>
			</div>
			<div class="el-card__body" >
				<table id="data_list" class="table table-striped" width="100%" >
					<thead></thead>
					<tbody></tbody>
					<tfoot></tfoot>
				</table>
			</div>
		</div>

		<!-- 注册列表查看.模态框 -->
		<div class="modal fade" id="showRegistryListModal" tabindex="-1" role="dialog"  aria-hidden="true">
			<div class="modal-dialog">
				<div class="modal-content">
					<div class="modal-header">
						<h4 class="modal-title" >${I18n.jobinfo_opt_registryinfo}</h4>
					</div>
					<div class="modal-body">
						<div class="data" style="word-wrap: break-word;"></div>
					</div>
					<div class="modal-footer">
						<div class="xxl-toolbar" style="justify-content: center;" >
							<button type="button" class="el-button el-button--primary ok" data-dismiss="modal" >${I18n.system_ok}</button>
						</div>
					</div>
				</div>
			</div>
		</div>

		<!-- 新增.模态框 -->
		<div class="modal fade" id="addModal" tabindex="-1" role="dialog"  aria-hidden="true">
			<div class="modal-dialog ">
				<div class="modal-content">
					<div class="modal-header">
						<h4 class="modal-title" >${I18n.system_opt_add} ${I18n.jobgroup}</h4>
					</div>
					<div class="modal-body">
						<form class="form-horizontal form" role="form" >
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">AppName<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" name="appname" placeholder="${I18n.system_please_input}AppName" maxlength="64" ></div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.jobgroup_field_title}<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" name="name" placeholder="${I18n.system_please_input}${I18n.jobgroup_field_title}" maxlength="64" ></div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.jobgroup_field_addressType}<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18">
									<input type="radio" name="addressType" value="0" checked />${I18n.jobgroup_field_addressType_0}
									&nbsp;&nbsp;&nbsp;&nbsp;
									<input type="radio" name="addressType" value="1" />${I18n.jobgroup_field_addressType_1}
								</div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.jobgroup_field_registryList}<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18">
									<textarea class="textarea form-control" name="addressList" maxlength="20000" placeholder="${I18n.jobgroup_field_registryList_placeholder}" readonly="readonly" rows="5"></textarea>
								</div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">AccessToken<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" name="accessToken" placeholder="${I18n.system_please_input}AccessToken" maxlength="50" ></div>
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
			<div class="modal-dialog ">
				<div class="modal-content">
					<div class="modal-header">
						<h4 class="modal-title" >${I18n.system_opt_edit} ${I18n.jobgroup}</h4>
					</div>
					<div class="modal-body">
						<form class="form-horizontal form" role="form" >
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">AppName<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" name="appname" placeholder="${I18n.system_please_input}AppName" maxlength="64" readonly ></div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.jobgroup_field_title}<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" name="name" placeholder="${I18n.system_please_input}${I18n.jobgroup_field_title}" maxlength="64" ></div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.jobgroup_field_addressType}<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18">
									<input type="radio" name="addressType" value="0" />${I18n.jobgroup_field_addressType_0}
									&nbsp;&nbsp;&nbsp;&nbsp;
									<input type="radio" name="addressType" value="1" />${I18n.jobgroup_field_addressType_1}
								</div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">${I18n.jobgroup_field_registryList}<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18">
									<textarea class="textarea form-control" name="addressList" maxlength="20000" placeholder="${I18n.jobgroup_field_registryList_placeholder}" readonly="readonly" rows="5"></textarea>
								</div>
							</div>
							<div class="el-row xxl-gutter form-group">
								<label for="lastname" class="el-col el-col-xs-24 el-col-sm-6 control-label">AccessToken<font color="red">*</font></label>
								<div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" name="accessToken" placeholder="${I18n.system_please_input}AccessToken" maxlength="50" ></div>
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
			url: base_url + "/jobgroup/pageList",
			queryParams: function (params) {
				var obj = {};
				obj.appname = $('#appname').val();
				obj.name = $('#name').val();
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
					title: 'AppName',
					field: 'appname',
					width: '25',
					widthUnit: '%',
					align: 'left'
				},{
					title: I18n.jobgroup_field_title,
					field: 'name',
					width: '25',
					widthUnit: '%'
				},{
					title: 'AccessToken',
					field: 'accessToken',
					width: '20',
					widthUnit: '%',
					align: 'left'
				},{
					title: I18n.jobgroup_field_addressType,
					field: 'addressType',
					width: '10',
					widthUnit: '%',
					formatter: function(value, row, index) {
						if (row.addressType == 0) {
							return I18n.jobgroup_field_addressType_0;
						} else {
							return I18n.jobgroup_field_addressType_1;
						}
					}
				},{
					title: 'OnLine' + I18n.jobgroup_field_registryList,
					field: 'registryList',
					width: '15',
					widthUnit: '%',
					formatter: function(value, row, index) {
						tableData['key' + row.id] = row;
						return row.registryList
								?'<a class="show_registryList" href="javascript:;" _id="'+ row.id +'" >' + I18n.system_show +' ( ' + row.registryList.length+ ' ）</a>'
								:I18n.system_empty;
					}
				}
			]
		});

		// job registryinfo
		var tableData = {};
		$("#data_list").on('click', '.show_registryList',function() {
			var id = $(this).attr("_id");
			var row = tableData['key'+id];

			var html = '<table class="table"><tbody>';
			if (row.registryList) {
				for (var index in row.registryList) {
					html += '<tr><th style="width: 64px;" >' + (parseInt(index)+1) + '</th>';
					html += '<td><span class="el-tag el-tag--success" >' + row.registryList[index] + '</span></td></tr>';
				}
			}
			html += '</tbody></table>';

			$('#showRegistryListModal .data').html(html);
			$('#showRegistryListModal').modal({backdrop: false, keyboard: false}).modal('show');
		});

		/**
		 * init delete
		 */
		$.adminTable.initDelete({
			url: base_url + "/jobgroup/delete"
		});

		/**
		 * init add
		 */
		// add validator method
		jQuery.validator.addMethod("appnameValid", function(value, element) {
			var length = value.length;
			var valid = /^[a-z][a-z0-9-]*$/;
			return this.optional(element) || valid.test(value);
		}, I18n.jobgroup_field_appname_limit );
		// add validator method
		jQuery.validator.addMethod("accessTokenValid", function(value, element) {
			var valid = /^[a-z][a-z0-9_]*$/;
			return this.optional(element) || valid.test(value);
		}, I18n.jobgroup_field_accesstoken_limit );
		$.adminTable.initAdd( {
			url: base_url + "/jobgroup/insert",
			rules : {
				appname : {
					required : true,
					rangelength:[4,64],
					appnameValid : true
				},
				name : {
					required : true,
					rangelength:[4, 64]
				},
				accessToken : {
					required : true,
					rangelength:[4, 50],
					accessTokenValid: true
				}
			},
			messages : {
				appname : {
					required : I18n.system_please_input+"AppName",
					rangelength: I18n.system_length_limit + ' [4~64]'
				},
				name : {
					required : I18n.system_please_input + I18n.jobgroup_field_title ,
					rangelength: I18n.system_length_limit + ' [4~12]' ,
				},
				accessToken : {
					required : I18n.system_please_input,
					rangelength: I18n.system_length_limit + " [4-50]"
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

		// addressType change
		$("#addModal input[name=addressType], #updateModal input[name=addressType]").click(function(){
			var addressType = $(this).val();
			var $addressList = $(this).parents("form").find("textarea[name=addressList]");
			if (addressType == 0) {
				$addressList.css("background-color", "var(--el-fill-color-light)");	// 自动注册
				$addressList.attr("readonly","readonly");
				$addressList.val("");
			} else {
				$addressList.css("background-color", "var(--el-fill-color-blank)");
				$addressList.removeAttr("readonly");
			}
		});

		/**
		 * init update
		 */
		$.adminTable.initUpdate( {
			url: base_url + "/jobgroup/update",
			writeFormData: function(row) {

				$("#updateModal .form input[name='id']").val( row.id );
				$("#updateModal .form input[name='appname']").val( row.appname );
				$("#updateModal .form input[name='name']").val( row.name );

				// 注册方式
				$("#updateModal .form input[name='addressType']").removeAttr('checked');
				$("#updateModal .form input[name='addressType'][value='"+ row.addressType +"']").click();
				// 机器地址
				$("#updateModal .form textarea[name='addressList']").val( row.addressList );
				// accessToken
				$("#updateModal .form input[name='accessToken']").val( row.accessToken );

			},
			rules : {
				name : {
					required : true,
					rangelength:[4, 64]
				},
				accessToken : {
					required : false,
					rangelength:[4, 50],
					accessTokenValid: true
				}
			},
			messages : {
				name : {
					required : I18n.system_please_input + I18n.jobgroup_field_title ,
					rangelength: I18n.system_length_limit + ' [4~12]'
				},
				accessToken : {
					required : I18n.system_please_input,
					rangelength: I18n.system_lengh_limit + " [4-50]"
				}
			},
			readFormData: function() {
				// request
				return $("#updateModal .form").serializeArray();
			}
		});

	});

</script>
<!-- 3-script end -->

</body>
</html>
