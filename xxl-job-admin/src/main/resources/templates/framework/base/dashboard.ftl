<!DOCTYPE html>
<html>
<head>
    <#-- import macro -->
    <#import "../common/common.macro.ftl" as netCommon>

    <!-- 1-style start -->
    <@netCommon.commonStyle />
    <link rel="stylesheet" href="${request.contextPath}/static/adminlte/bower_components/bootstrap-daterangepicker/daterangepicker.css">
    <!-- 1-style end -->

</head>
<body>
<div class="el-container xxl-page">
    <main class="el-main">

        <#-- 2-biz start -->

        <!-- 任务信息 -->
        <div class="el-row xxl-gutter">

            <#-- 任务信息 -->
            <div class="el-col el-col-xs-24 el-col-sm-12 el-col-md-8">
                <div class="el-card is-always-shadow">
                    <div class="el-card__body">
                        <div class="xxl-stat">
                            <span class="el-avatar" style="--el-avatar-size: 48px; --el-avatar-bg-color: var(--el-color-primary-light-9); --el-avatar-text-color: var(--el-color-primary); --el-avatar-icon-size: 20px;"><i class="fa fa-flag-o"></i></span>
                            <div class="el-statistic">
                                <div class="el-statistic__head">${I18n.job_dashboard_job_num}</div>
                                <div class="el-statistic__content"><span class="el-statistic__value">${jobInfoCount}</span></div>
                            </div>
                        </div>
                        <p style="margin: 12px 0 0; font-size: var(--el-font-size-extra-small); color: var(--el-text-color-secondary);">${I18n.job_dashboard_job_num_tip}</p>
                    </div>
                </div>
            </div>

            <#-- 调度信息 -->
            <div class="el-col el-col-xs-24 el-col-sm-12 el-col-md-8">
                <div class="el-card is-always-shadow">
                    <div class="el-card__body">
                        <div class="xxl-stat">
                            <span class="el-avatar" style="--el-avatar-size: 48px; --el-avatar-bg-color: var(--el-color-warning-light-9); --el-avatar-text-color: var(--el-color-warning); --el-avatar-icon-size: 20px;"><i class="fa fa-calendar"></i></span>
                            <div class="el-statistic">
                                <div class="el-statistic__head">${I18n.job_dashboard_trigger_num}</div>
                                <div class="el-statistic__content"><span class="el-statistic__value">${jobLogCount}</span></div>
                            </div>
                        </div>
                        <p style="margin: 12px 0 0; font-size: var(--el-font-size-extra-small); color: var(--el-text-color-secondary);">
                            ${I18n.job_dashboard_trigger_num_tip}
                            <#--<#if jobLogCount gt 0>
                                调度成功率：${(jobLogSuccessCount*100/jobLogCount)?string("0.00")}<small>%</small>
                            </#if>-->
                        </p>
                    </div>
                </div>
            </div>

            <#-- 执行器 -->
            <div class="el-col el-col-xs-24 el-col-sm-12 el-col-md-8">
                <div class="el-card is-always-shadow">
                    <div class="el-card__body">
                        <div class="xxl-stat">
                            <span class="el-avatar" style="--el-avatar-size: 48px; --el-avatar-bg-color: var(--el-color-success-light-9); --el-avatar-text-color: var(--el-color-success); --el-avatar-icon-size: 20px;"><i class="fa fa-cogs"></i></span>
                            <div class="el-statistic">
                                <div class="el-statistic__head">${I18n.job_dashboard_jobgroup_num}</div>
                                <div class="el-statistic__content"><span class="el-statistic__value">${executorCount}</span></div>
                            </div>
                        </div>
                        <p style="margin: 12px 0 0; font-size: var(--el-font-size-extra-small); color: var(--el-text-color-secondary);">${I18n.job_dashboard_jobgroup_num_tip}</p>
                    </div>
                </div>
            </div>

        </div>

        <#-- 调度报表：时间区间筛选，左侧折线图 + 右侧饼图 -->
        <div class="el-card is-always-shadow">
            <div class="el-card__header" style="display: flex; align-items: center; justify-content: space-between;">
                <span>${I18n.job_dashboard_report}</span>
                <button type="button" class="el-button el-button--primary el-button--small" id="filterTime" >
                    <i class="fa fa-calendar"></i>
                </button>
            </div>
            <div class="el-card__body">
                <div class="el-row xxl-gutter">
                    <#-- 左侧折线图 -->
                    <div class="el-col el-col-xs-24 el-col-md-16">
                        <div id="lineChart" style="height: 350px;"></div>
                    </div>
                    <#-- 右侧饼图 -->
                    <div class="el-col el-col-xs-24 el-col-md-8">
                        <div id="pieChart" style="height: 350px;"></div>
                    </div>
                </div>
            </div>
        </div>

        <#-- 2-biz end -->

    </main>
</div>

<!-- 3-script start -->
<@netCommon.commonScript />
<!-- daterangepicker -->
<script src="${request.contextPath}/static/adminlte/bower_components/moment/moment.min.js"></script>
<script src="${request.contextPath}/static/adminlte/bower_components/bootstrap-daterangepicker/daterangepicker.js"></script>
<!-- echarts -->
<script src="${request.contextPath}/static/plugins/echarts/echarts.common.min.js"></script>
<script>
$(function () {

    // filter Time
    var rangesConf = {};
    rangesConf[I18n.daterangepicker_ranges_today] = [moment().startOf('day'), moment().endOf('day')];
    rangesConf[I18n.daterangepicker_ranges_yesterday] = [moment().subtract(1, 'days').startOf('day'), moment().subtract(1, 'days').endOf('day')];
    rangesConf[I18n.daterangepicker_ranges_this_month] = [moment().startOf('month'), moment().endOf('month')];
    rangesConf[I18n.daterangepicker_ranges_last_month] = [moment().subtract(1, 'months').startOf('month'), moment().subtract(1, 'months').endOf('month')];
    rangesConf[I18n.daterangepicker_ranges_recent_week] = [moment().subtract(1, 'weeks').startOf('day'), moment().endOf('day')];
    rangesConf[I18n.daterangepicker_ranges_recent_month] = [moment().subtract(1, 'months').startOf('day'), moment().endOf('day')];

    $('#filterTime').daterangepicker({
        autoApply:false,
        singleDatePicker:false,
        showDropdowns:false,        // 是否显示年月选择条件
        timePicker: true, 			// 是否显示小时和分钟选择条件
        timePickerIncrement: 10, 	// 时间的增量，单位为分钟
        timePicker24Hour : true,
        opens : 'left', //日期选择框的弹出位置
        ranges: rangesConf,
        locale : {
            format: 'YYYY-MM-DD HH:mm:ss',
            separator : ' - ',
            customRangeLabel : I18n.daterangepicker_custom_name ,
            applyLabel : I18n.system_ok ,
            cancelLabel : I18n.system_cancel ,
            fromLabel : I18n.daterangepicker_custom_starttime ,
            toLabel : I18n.daterangepicker_custom_endtime ,
            daysOfWeek : I18n.daterangepicker_custom_daysofweek.split(',') ,        // '日', '一', '二', '三', '四', '五', '六'
            monthNames : I18n.daterangepicker_custom_monthnames.split(',') ,        // '一月', '二月', '三月', '四月', '五月', '六月', '七月', '八月', '九月', '十月', '十一月', '十二月'
            firstDay : 1
        },
        startDate: rangesConf[I18n.daterangepicker_ranges_recent_week][0] ,
        endDate: rangesConf[I18n.daterangepicker_ranges_recent_week][1]
    }, function (start, end, label) {
        freshChartDate(start, end);
    });
    freshChartDate(rangesConf[I18n.daterangepicker_ranges_recent_week][0], rangesConf[I18n.daterangepicker_ranges_recent_week][1]);

    /**
     * fresh Chart Date
     *
     * @param startDate
     * @param endDate
     */
    function freshChartDate(startDate, endDate) {
        $.ajax({
            type : 'POST',
            url : base_url + '/chartInfo',
            data : {
                'startDate':startDate.format('YYYY-MM-DD HH:mm:ss'),
                'endDate':endDate.format('YYYY-MM-DD HH:mm:ss')
            },
            dataType : "json",
            success : function(data){
                if (data.code == 200) {
                    lineChartInit(data.data)
                    pieChartInit(data.data);
                } else {
                    layer.open({
                        title: I18n.system_tips ,
                        btn: [ I18n.system_ok ],
                        content: (data.msg || I18n.job_dashboard_report_loaddata_fail ),
                        icon: '2'
                    });
                }
            }
        });
    }

    /**
     * line Chart Init
     */
    function lineChartInit(data) {
        var option = {
            title: {
                text: I18n.job_dashboard_date_report
            },
            tooltip : {
                trigger: 'axis',
                axisPointer: {
                    type: 'cross',
                    label: {
                        backgroundColor: '#6a7985'
                    }
                }
            },
            legend: {
                data:[I18n.joblog_status_suc, I18n.joblog_status_fail, I18n.joblog_status_running]
            },
            toolbox: {
                feature: {
                    /*saveAsImage: {}*/
                }
            },
            grid: {
                left: '3%',
                right: '4%',
                bottom: '3%',
                containLabel: true
            },
            xAxis : [
                {
                    type : 'category',
                    boundaryGap : false,
                    data : data.triggerDayList
                }
            ],
            yAxis : [
                {
                    type : 'value'
                }
            ],
            series : [
                {
                    name:I18n.joblog_status_suc,
                    type:'line',
                    smooth: true,
                    stack: 'Total',
                    areaStyle: {normal: {}},
                    data: data.triggerDayCountSucList
                },
                {
                    name:I18n.joblog_status_fail,
                    type:'line',
                    smooth: true,
                    stack: 'Total',
                    label: {
                        normal: {
                            show: true,
                            position: 'top'
                        }
                    },
                    areaStyle: {normal: {}},
                    data: data.triggerDayCountFailList
                },
                {
                    name:I18n.joblog_status_running,
                    type:'line',
                    smooth: true,
                    stack: 'Total',
                    areaStyle: {normal: {}},
                    data: data.triggerDayCountRunningList
                }
            ],
            color: ['#67c23a', '#f56c6c', '#e6a23c']
        };

        var lineChart = echarts.init(document.getElementById('lineChart'));
        lineChart.setOption(option);
    }

    /**
     * pie Chart Init
     */
    function pieChartInit(data) {
        var option = {
            title : {
                text: I18n.job_dashboard_rate_report ,
                /*subtext: 'subtext',*/
                x:'center'
            },
            tooltip : {
                trigger: 'item',
                formatter: "{b} : {c} ({d}%)"
            },
            legend: {
                orient: 'vertical',
                left: 'left',
                data: [I18n.joblog_status_suc, I18n.joblog_status_fail, I18n.joblog_status_running ]
            },
            series : [
                {
                    //name: '分布比例',
                    type: 'pie',
                    radius : ['45%', '68%'],
                    center: ['50%', '60%'],
                    data:[
                        {
                            name:I18n.joblog_status_suc,
                            value:data.triggerCountSucTotal
                        },
                        {
                            name:I18n.joblog_status_fail,
                            value:data.triggerCountFailTotal
                        },
                        {
                            name:I18n.joblog_status_running,
                            value:data.triggerCountRunningTotal
                        }
                    ],
                    itemStyle: {
                        emphasis: {
                            shadowBlur: 10,
                            shadowOffsetX: 0,
                            shadowColor: 'rgba(0, 0, 0, 0.5)'
                        }
                    }
                }
            ],
            color: ['#67c23a', '#f56c6c', '#e6a23c']
        };
        var pieChart = echarts.init(document.getElementById('pieChart'));
        pieChart.setOption(option);
    }

});
</script>
<!-- 3-script end -->

</body>
</html>
