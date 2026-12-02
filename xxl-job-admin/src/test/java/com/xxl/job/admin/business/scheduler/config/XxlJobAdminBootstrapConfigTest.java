package com.xxl.job.admin.business.scheduler.config;

import org.junit.jupiter.api.Test;

import java.lang.reflect.Field;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class XxlJobAdminBootstrapConfigTest {

    @Test
    void triggerPoolFloorsAndPreReadCount() throws Exception {
        XxlJobAdminBootstrap bootstrap = new XxlJobAdminBootstrap();

        set(bootstrap, "triggerPoolFastMax", 5);
        set(bootstrap, "triggerPoolSlowMax", 3);
        assertEquals(20, bootstrap.getTriggerPoolFastMax());
        assertEquals(10, bootstrap.getTriggerPoolSlowMax());
        assertEquals(300, bootstrap.getPreReadCount());

        set(bootstrap, "triggerPoolFastMax", 100);
        set(bootstrap, "triggerPoolSlowMax", 50);
        assertEquals(1500, bootstrap.getPreReadCount());

        set(bootstrap, "triggerPoolFastMax", 400);
        set(bootstrap, "triggerPoolSlowMax", 300);
        assertEquals(5000, bootstrap.getPreReadCount());
    }

    @Test
    void triggerPoolQueueSizes() throws Exception {
        XxlJobAdminBootstrap bootstrap = new XxlJobAdminBootstrap();
        assertEquals(1000, bootstrap.getTriggerPoolFastQueueSize());
        assertEquals(2000, bootstrap.getTriggerPoolSlowQueueSize());

        set(bootstrap, "triggerPoolFastQueueSize", 500);
        set(bootstrap, "triggerPoolSlowQueueSize", 800);
        assertEquals(500, bootstrap.getTriggerPoolFastQueueSize());
        assertEquals(800, bootstrap.getTriggerPoolSlowQueueSize());
    }

    private static void set(Object target, String fieldName, Object value) throws Exception {
        Field field = target.getClass().getDeclaredField(fieldName);
        field.setAccessible(true);
        field.set(target, value);
    }
}
