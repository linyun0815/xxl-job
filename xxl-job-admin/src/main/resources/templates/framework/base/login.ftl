<!DOCTYPE html>
<html>
<head>
	<#-- import macro -->
	<#import "../common/common.macro.ftl" as netCommon>

	<!-- 1-style start -->
	<@netCommon.commonStyle />
	<!-- 1-style end -->

</head>
<body>

	<!-- 2-biz start -->
	<div class="el-container xxl-page">
		<main class="el-main" style="justify-content: center;">

			<div class="el-row is-justify-center xxl-gutter">
				<div class="el-col el-col-xs-24 el-col-sm-16 el-col-md-12 el-col-lg-8">

					<div class="el-card is-always-shadow">

						<div class="el-card__header">
							<div style="display: flex; align-items: center; gap: 12px;">
								<span class="el-avatar" style="--el-avatar-size: 40px; --el-avatar-bg-color: var(--el-color-primary);"><i class="fa fa-bolt" aria-hidden="true"></i></span>
								<div>
									<h1 style="margin: 0; font-size: var(--el-font-size-large); font-weight: 600; color: var(--el-text-color-primary);">${I18n.admin_name}</h1>
									<p style="margin: 2px 0 0; font-size: var(--el-font-size-small); color: var(--el-text-color-secondary);">${I18n.admin_name_full}</p>
								</div>
							</div>
						</div>

						<div class="el-card__body">
							<form id="loginForm" class="el-form" method="post" >

								<div class="el-form-item">
									<div class="el-form-item__content">
										<div class="el-input">
											<div class="el-input__wrapper">
												<span class="el-input__prefix"><span class="el-input__prefix-inner"><i class="fa fa-user" aria-hidden="true"></i></span></span>
												<input type="text" class="el-input__inner" name="userName" placeholder="${I18n.login_username_placeholder}" maxlength="20" autocomplete="username" autofocus >
											</div>
										</div>
									</div>
								</div>

								<div class="el-form-item">
									<div class="el-form-item__content">
										<div class="el-input">
											<div class="el-input__wrapper">
												<span class="el-input__prefix"><span class="el-input__prefix-inner"><i class="fa fa-lock" aria-hidden="true"></i></span></span>
												<input type="password" class="el-input__inner" name="password" placeholder="${I18n.login_password_placeholder}" maxlength="20" autocomplete="current-password" >
											</div>
										</div>
									</div>
								</div>

								<div class="el-form-item">
									<div class="el-form-item__content">
										<label class="el-checkbox">
											<span class="el-checkbox__input">
												<input type="checkbox" class="el-checkbox__original" name="ifRemember" >
												<span class="el-checkbox__inner"></span>
											</span>
											<span class="el-checkbox__label">${I18n.login_remember_me}</span>
										</label>
									</div>
								</div>

								<button type="submit" class="el-button el-button--primary" style="width: 100%;" >${I18n.login_btn}</button>

							</form>
						</div>

					</div>

					<p style="margin: 16px 0 0; text-align: center; font-size: var(--el-font-size-extra-small); color: var(--el-text-color-secondary);">Copyright &copy; 2015-${.now?string('yyyy')} xuxueli</p>

				</div>
			</div>

		</main>
	</div>
	<!-- 2-biz end -->

<!-- 3-script start -->
<@netCommon.commonScript />
<script>
$(function () {

	// login Form Valid
	var loginFormValid = $("#loginForm").validate({
		errorElement : 'span',
		errorClass : 'el-form-item__error',
		focusInvalid : true,
		rules : {
			userName : {
				required : true ,
				minlength: 4,
				maxlength: 20
			},
			password : {
				required : true ,
				minlength: 4,
				maxlength: 20
			}
		},
		messages : {
			userName : {
				required  : I18n.login_username_empty,
				minlength : I18n.login_username_lt_4
			},
			password : {
				required : I18n.login_password_empty  ,
				minlength : I18n.login_password_lt_4
				/*,maxlength:"登录密码不应超过18位"*/
			}
		},
		highlight : function(element) {
			$(element).closest('.el-form-item').addClass('is-error');
		},
		success : function(label) {
			label.closest('.el-form-item').removeClass('is-error');
			label.remove();
		},
		errorPlacement : function(error, element) {
			element.closest('.el-form-item__content').append(error);
		},
		submitHandler : function(form) {
			$.post(base_url + "/auth/doLogin", $("#loginForm").serialize(), function(data, status) {
				if (data.code === 200) {
					layer.msg( I18n.login_success );
					setTimeout(function(){
						window.location.href = base_url + "/";
					}, 500);
				} else {
					layer.open({
						title: I18n.system_tips,
						btn: [ I18n.system_ok ],
						content: (data.msg || I18n.login_fail ),
						icon: '2'
					});
				}
			});
		}
	});

});
</script>
<!-- 3-script end -->


</body>
</html>
