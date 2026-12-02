package com.xxl.job.admin.business.scheduler.thread;

import com.xxl.job.admin.business.model.XxlJobGroup;
import org.junit.jupiter.api.Test;

import java.util.Date;
import java.util.HashMap;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

public class JobRegistryHelperDiffTest {

    @Test
    void sameGroup_comparesBusinessFields() {
        XxlJobGroup left = group(1, "system-server", "system", "127.0.0.1:9999", "default_token");
        XxlJobGroup right = group(1, "system-server", "system", "127.0.0.1:9999", "default_token");
        right.setUpdateTime(new Date());
        assertTrue(JobRegistryHelper.sameGroup(left, right));

        right.setAddressList("127.0.0.1:9998");
        assertFalse(JobRegistryHelper.sameGroup(left, right));
    }

    @Test
    void sameGroup_detectsTokenChange() {
        XxlJobGroup left = group(1, "system-server", "system", "127.0.0.1:9999", "default_token");
        XxlJobGroup right = group(1, "system-server", "system", "127.0.0.1:9999", "other_token");
        assertFalse(JobRegistryHelper.sameGroup(left, right));
    }

    @Test
    void sameGroupCache_comparesAllEntries() {
        Map<String, XxlJobGroup> oldCache = new HashMap<>();
        oldCache.put("system-server", group(1, "system-server", "system", "127.0.0.1:9999", "default_token"));

        Map<String, XxlJobGroup> sameCache = new HashMap<>();
        sameCache.put("system-server", group(1, "system-server", "system", "127.0.0.1:9999", "default_token"));
        assertTrue(JobRegistryHelper.sameGroupCache(oldCache, sameCache));

        Map<String, XxlJobGroup> changedCache = new HashMap<>();
        changedCache.put("system-server", group(1, "system-server", "system", "127.0.0.1:9998", "default_token"));
        assertFalse(JobRegistryHelper.sameGroupCache(oldCache, changedCache));

        assertFalse(JobRegistryHelper.sameGroupCache(oldCache, new HashMap<>()));
    }

    private XxlJobGroup group(int id, String appname, String name, String addressList, String accessToken) {
        XxlJobGroup group = new XxlJobGroup();
        group.setId(id);
        group.setAppname(appname);
        group.setName(name);
        group.setAddressType(0);
        group.setAddressList(addressList);
        group.setAccessToken(accessToken);
        return group;
    }
}
