package com.xxl.job.core.context;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;

public class XxlJobContextClearTest {

    @Test
    void clear_releasesContext() {
        XxlJobContext.setXxlJobContext(new XxlJobContext(
                1, "param", 1L, System.currentTimeMillis(), "/tmp/1.log", 0, 1));
        assertNotNull(XxlJobContext.getXxlJobContext());

        XxlJobContext.clear();

        assertNull(XxlJobContext.getXxlJobContext());
    }
}
