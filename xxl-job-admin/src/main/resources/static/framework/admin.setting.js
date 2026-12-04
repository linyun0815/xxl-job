/*!
* Admin Setting for XXL-BOOT
* ================
*
* 1、logout：         退出登录
* 2、updatePwd：      修改密码
* 3、slideToTop：     回到顶部
* 4、change skin：    切换皮肤
* 5、menu：           目录展开/收起、激活项父级展开
* 6、sidebar：        侧边栏收展（桌面端）/ 抽屉（md 断点以下）
*
* @author       xuxueli
* @repository   https://github.com/xuxueli/xxl-boot
*/
$(function(){

    // ---------------------- logout ----------------------

    /**
     * logout
     */
    $("#logoutBtn").click(function(){
        layer.confirm( I18n.logout_confirm , {
            icon: 3,
            title: I18n.system_tips ,
            btn: [ I18n.system_ok, I18n.system_cancel ]
        }, function(index){
            layer.close(index);

            $.post(base_url + "/auth/logout", function(data, status) {
                if (data.code == "200") {
                    layer.msg( I18n.logout_success );
                    setTimeout(function(){
                        window.location.href = base_url + "/";
                    }, 500);
                } else {
                    layer.open({
                        title: I18n.system_tips ,
                        btn: [ I18n.system_ok ],
                        content: (data.msg || I18n.logout_fail),
                        icon: '2'
                    });
                }
            });
        });

    });

    // ---------------------- update pwd ----------------------

    /**
     * updatePwd Modal
     */
    let updatePwd = $(`
        <!-- 修改密码.模态框 -->
        <div class="modal fade" id="updatePwdModal" tabindex="-1" role="dialog"  aria-hidden="true">
            <div class="modal-dialog ">
                <div class="modal-content">
                    <div class="modal-header">
                        <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">×</span></button>
                        <h4 class="modal-title" >` + I18n.change_pwd +`</h4>
                    </div>
                    <div class="modal-body">
                        <form class="form-horizontal form" role="form" >
                            <div class="el-row form-group">
                                <label class="el-col el-col-xs-24 el-col-sm-6 control-label">` + I18n.change_pwd_field_oldpwd +`<font color="red">*</font></label>
                                <div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" name="oldPassword" placeholder="` + I18n.system_please_input + I18n.change_pwd_field_oldpwd + `" maxlength="20" ></div>
                            </div>
                            <div class="el-row form-group">
                                <label class="el-col el-col-xs-24 el-col-sm-6 control-label">` + I18n.change_pwd_field_newpwd +` <font color="red">*</font></label>
                                <div class="el-col el-col-xs-24 el-col-sm-18"><input type="text" class="form-control" name="password" placeholder="` + I18n.system_please_input + I18n.change_pwd_field_newpwd + `" maxlength="20" ></div>
                            </div>

                            <div class="el-divider el-divider--horizontal"></div>
                            <div class="xxl-toolbar" style="justify-content: center;" >
                                <button type="submit" class="el-button el-button--primary"  >` + I18n.system_save +`</button>
                                <button type="button" class="el-button" data-dismiss="modal">` + I18n.system_cancel +`</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    `);
    $('body').append(updatePwd);

    /**
     * updatePwd
     */
    $('#updatePwd').on('click', function(){
        $('#updatePwdModal').modal({backdrop: false, keyboard: false}).modal('show');
    });
    var updatePwdModalValidate = $("#updatePwdModal .form").validate({
        errorElement : 'span',
        errorClass : 'help-block',
        focusInvalid : true,
        rules : {
            oldPassword : {
                required : true ,
                rangelength:[4,50]
            },
            password : {
                required : true ,
                rangelength:[4,50]
            }
        },
        messages : {
            oldPassword : {
                required : I18n.system_please_input +I18n.change_pwd_field_oldpwd,
                rangelength : "密码长度限制为4~50"
            },
            password : {
                required : I18n.system_please_input + I18n.change_pwd_field_newpwd,
                rangelength : "密码长度限制为4~50"
            }
        },
        highlight : function(element) {
            $(element).closest('.form-group').addClass('has-error');
        },
        success : function(label) {
            label.closest('.form-group').removeClass('has-error');
            label.remove();
        },
        errorPlacement : function(error, element) {
            element.parent('div').append(error);
        },
        submitHandler : function(form) {
            $.post(base_url + "/auth/updatePwd",  $("#updatePwdModal .form").serialize(), function(data, status) {
                if (data.code == 200) {
                    $('#updatePwdModal').modal('hide');

                    layer.msg( I18n.change_pwd_suc_to_logout );
                    setTimeout(function(){
                        $.post(base_url + "/auth/logout", function(data, status) {
                            if (data.code == 200) {
                                window.location.href = base_url + "/";
                            } else {
                                layer.open({
                                    icon: '2',
                                    content: (data.msg|| I18n.logout_fail)
                                });
                            }
                        });
                    }, 500);
                } else {
                    layer.open({
                        icon: '2',
                        content: (data.msg|| I18n.change_pwd + I18n.system_fail )
                    });
                }
            });
        }
    });
    $("#updatePwdModal").on('hide.bs.modal', function () {
        $("#updatePwdModal .form")[0].reset();
        updatePwdModalValidate.resetForm();
        $("#updatePwdModal .form .form-group").removeClass("has-error");
    });

    // ---------------------- slideToTop ----------------------

    /**
     * slideToTop Html（Element Plus el-backtop）
     */
    var slideToTop = $('<div class="el-backtop" style="right: 20px; bottom: 20px; display: none;"><i class="fa fa-chevron-up el-backtop__icon"></i></div>');
    $('body').append(slideToTop);
    $(window).scroll(function () {
        if ($(window).scrollTop() >= 150) {
            if (!$(slideToTop).is(':visible')) {
                $(slideToTop).fadeIn(500);
            }
        } else {
            $(slideToTop).fadeOut(500);
        }
    });

    /**
     * slideToTop click
     */
    $(slideToTop).click(function () {
        $("html,body").animate({		// firefox ie not support body, chrome support body. but found that new version chrome not support body too.
            scrollTop: 0
        }, 100);
    });

    // ---------------------- change skin ----------------------

    /**
     * skinModal
     */
    let skinModal = $(`
        <!-- 主题切换.模态框 -->
        <div class="modal fade" id="skinModal" tabindex="-1" role="dialog"  aria-hidden="true">
            <div class="modal-dialog ">
                <div class="modal-content">
                    <div class="modal-header">
                        <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">×</span></button>
                        <h4 class="modal-title" >` + I18n.change_skin +`</h4>
                    </div>
                    <div class="modal-body">
                        <!-- 主题列表：深色导航 -->
                        <div class="el-row xxl-gutter" >
                            <div class="el-col el-col-xs-12 el-col-sm-8" >
                                <button type="button" class="el-button el-button--small" data-skin="skin-blue" style="--el-button-bg-color: #409eff; --el-button-border-color: #409eff; --el-button-text-color: #fff; width: 100%;" >Blue</button>
                            </div>
                            <div class="el-col el-col-xs-12 el-col-sm-8" >
                                <button type="button" class="el-button el-button--small" data-skin="skin-black" style="--el-button-bg-color: #909399; --el-button-border-color: #909399; --el-button-text-color: #fff; width: 100%;" >Black</button>
                            </div>
                            <div class="el-col el-col-xs-12 el-col-sm-8" >
                                <button type="button" class="el-button el-button--small" data-skin="skin-purple" style="--el-button-bg-color: #7c5cf0; --el-button-border-color: #7c5cf0; --el-button-text-color: #fff; width: 100%;" >Purple</button>
                            </div>
                            <div class="el-col el-col-xs-12 el-col-sm-8" >
                                <button type="button" class="el-button el-button--small" data-skin="skin-green" style="--el-button-bg-color: #67c23a; --el-button-border-color: #67c23a; --el-button-text-color: #fff; width: 100%;" >Green</button>
                            </div>
                            <div class="el-col el-col-xs-12 el-col-sm-8" >
                                <button type="button" class="el-button el-button--small" data-skin="skin-red" style="--el-button-bg-color: #f56c6c; --el-button-border-color: #f56c6c; --el-button-text-color: #fff; width: 100%;" >Red</button>
                            </div>
                            <div class="el-col el-col-xs-12 el-col-sm-8" >
                                <button type="button" class="el-button el-button--small" data-skin="skin-yellow" style="--el-button-bg-color: #e6a23c; --el-button-border-color: #e6a23c; --el-button-text-color: #fff; width: 100%;" >Yellow</button>
                            </div>
                        </div>
                        <!-- 主题列表：浅色导航 -->
                        <div class="el-row xxl-gutter" style="margin-top: 16px;" >
                            <div class="el-col el-col-xs-12 el-col-sm-8" >
                                <button type="button" class="el-button el-button--small is-plain" data-skin="skin-blue-light" style="--el-button-text-color: #409eff; --el-button-border-color: #a0cfff; --el-button-hover-text-color: #409eff; --el-button-hover-border-color: #409eff; --el-button-hover-bg-color: #ecf5ff; width: 100%;" >Blue(Light)</button>
                            </div>
                            <div class="el-col el-col-xs-12 el-col-sm-8" >
                                <button type="button" class="el-button el-button--small is-plain" data-skin="skin-black-light" style="--el-button-text-color: #909399; --el-button-border-color: #c8c9cc; --el-button-hover-text-color: #909399; --el-button-hover-border-color: #909399; --el-button-hover-bg-color: #f4f4f5; width: 100%;" >Black(Light)</button>
                            </div>
                            <div class="el-col el-col-xs-12 el-col-sm-8" >
                                <button type="button" class="el-button el-button--small is-plain" data-skin="skin-purple-light" style="--el-button-text-color: #7c5cf0; --el-button-border-color: #bdadf7; --el-button-hover-text-color: #7c5cf0; --el-button-hover-border-color: #7c5cf0; --el-button-hover-bg-color: #f2effd; width: 100%;" >Purple(Light)</button>
                            </div>
                            <div class="el-col el-col-xs-12 el-col-sm-8" >
                                <button type="button" class="el-button el-button--small is-plain" data-skin="skin-green-light" style="--el-button-text-color: #67c23a; --el-button-border-color: #b3e19d; --el-button-hover-text-color: #67c23a; --el-button-hover-border-color: #67c23a; --el-button-hover-bg-color: #f0f9eb; width: 100%;" >Green(Light)</button>
                            </div>
                            <div class="el-col el-col-xs-12 el-col-sm-8" >
                                <button type="button" class="el-button el-button--small is-plain" data-skin="skin-red-light" style="--el-button-text-color: #f56c6c; --el-button-border-color: #fab6b6; --el-button-hover-text-color: #f56c6c; --el-button-hover-border-color: #f56c6c; --el-button-hover-bg-color: #fef0f0; width: 100%;" >Red(Light)</button>
                            </div>
                            <div class="el-col el-col-xs-12 el-col-sm-8" >
                                <button type="button" class="el-button el-button--small is-plain" data-skin="skin-yellow-light" style="--el-button-text-color: #e6a23c; --el-button-border-color: #f3d19e; --el-button-hover-text-color: #e6a23c; --el-button-hover-border-color: #e6a23c; --el-button-hover-bg-color: #fdf6ec; width: 100%;" >Yellow(Light)</button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    `);
    $('body').append(skinModal);

    /**
     * skin opt
     */
    $('#changeSkin').on('click', function(){
        $('#skinModal').modal({backdrop: true, keyboard: false}).modal('show');
    });

    /**
     * skin list
     */
    var skins = [
        "skin-blue",
        "skin-black",
        "skin-purple",
        "skin-green",
        "skin-red",
        "skin-yellow",
        "skin-blue-light",
        "skin-black-light",
        "skin-purple-light",
        "skin-green-light",
        "skin-red-light",
        "skin-yellow-light"
    ];

    /**
     * skin change
     */
    $("[data-skin]").on('click', function(e) {
        var skin = $(this).data('skin');
        $.each(skins, function (i) {
            $("body").removeClass(skins[i]);
        });
        $("body").addClass(skin);
        store('admin_skin', skin);
        return false;
    });

    /**
     * skin init
     */
    let skin = loadStore('admin_skin');
    if (skin) {
        $.each(skins, function (i) {
            $("body").removeClass(skins[i]);
        });
        $("body").addClass(skin);
    }

    // ---------------------- localStorage ----------------------

    /**
     * store
     */
    function store(name, val) {
        if (typeof (Storage) !== "undefined") {
            localStorage.setItem(name, val);
        } else {
            window.alert('Please use a modern browser to properly view this template!');
        }
    }

    /**
     * get
     */
    function loadStore(name) {
        if (typeof (Storage) !== "undefined") {
            return localStorage.getItem(name);
        } else {
            window.alert('Please use a modern browser to properly view this template!');
        }
    }

    // ---------------------- menu ----------------------

    /**
     * 目录展开/收起
     */
    $('.sidebar-menu').on('click', '.el-sub-menu__title', function () {
        $(this).parent('.el-sub-menu').toggleClass('is-opened');
    });

    /**
     * 激活菜单项所在目录自动展开（admin.tab.js 维护 li.active）
     */
    function openActiveParents() {
        $('.sidebar-menu .el-menu-item.active').parents('.el-sub-menu').not('.is-opened').addClass('is-opened');
    }
    if ($('.sidebar-menu').length > 0) {
        openActiveParents();
        if (typeof MutationObserver === 'function') {
            new MutationObserver(openActiveParents).observe(document.querySelector('.sidebar-menu'), {
                attributes: true,
                attributeFilter: ['class'],
                subtree: true
            });
        }
    }

    // ---------------------- sidebar ----------------------

    // Element Plus md 断点（992px）以下，侧栏以抽屉形式展示
    var MOBILE_MAX_WIDTH = 991;

    function isMobile() {
        return window.innerWidth <= MOBILE_MAX_WIDTH;
    }

    // init menu status
    let sidebar = loadStore('admin_sidebar_status');
    if ( 'close' === sidebar ) {
        $('body').addClass('sidebar-collapse');
    } else {
        $('body').removeClass('sidebar-collapse');
    }

    // change menu status
    $('.sidebar-toggle').on('click', function(){
        if (isMobile()) {
            // 抽屉：展开 + 遮罩
            var opened = $('body').toggleClass('sidebar-open').hasClass('sidebar-open');
            if (opened) {
                if ($('.xxl-drawer-mask').length === 0) {
                    $('body').append('<div class="xxl-drawer-mask"></div>');
                }
            } else {
                $('.xxl-drawer-mask').remove();
            }
            return;
        }

        if ( 'close' === loadStore('admin_sidebar_status') ) {
            store('admin_sidebar_status', 'open')
        } else {
            store('admin_sidebar_status', 'close')
        }
        $('body').toggleClass('sidebar-collapse');
    });

    // 抽屉遮罩：点击关闭
    $(document).on('click', '.xxl-drawer-mask', function () {
        $('body').removeClass('sidebar-open');
        $(this).remove();
    });

    // 视口回到桌面端：复位抽屉
    $(window).on('resize', function () {
        if (!isMobile() && $('body').hasClass('sidebar-open')) {
            $('body').removeClass('sidebar-open');
            $('.xxl-drawer-mask').remove();
        }
    });

});
