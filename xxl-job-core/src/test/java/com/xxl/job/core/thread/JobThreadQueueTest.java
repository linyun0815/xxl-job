package com.xxl.job.core.thread;

import com.xxl.job.core.handler.IJobHandler;
import com.xxl.job.core.openapi.executor.dto.TriggerRequest;
import com.xxl.tool.response.Response;
import org.junit.jupiter.api.Test;

import java.lang.reflect.Field;
import java.util.concurrent.BlockingQueue;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

public class JobThreadQueueTest {

    @Test
    void triggerQueue_isBounded() throws Exception {
        IJobHandler handler = new IJobHandler() {
            @Override
            public void execute() {
            }
        };
        JobThread jobThread = new JobThread(1, handler, 2);

        assertTrue(jobThread.pushTriggerQueue(request(1)).isSuccess());
        assertTrue(jobThread.pushTriggerQueue(request(2)).isSuccess());

        Response<String> rejected = jobThread.pushTriggerQueue(request(3));
        assertFalse(rejected.isSuccess());
        assertEquals("trigger queue is full, jobId:1", rejected.getMsg());

        // the rejected logId must not stay in the dedup set, otherwise retries are lost
        Field queueField = JobThread.class.getDeclaredField("triggerQueue");
        queueField.setAccessible(true);
        BlockingQueue<?> queue = (BlockingQueue<?>) queueField.get(jobThread);
        queue.poll();

        assertTrue(jobThread.pushTriggerQueue(request(3)).isSuccess());
    }

    private TriggerRequest request(long logId) {
        TriggerRequest request = new TriggerRequest();
        request.setJobId(1);
        request.setLogId(logId);
        request.setLogDateTime(System.currentTimeMillis());
        return request;
    }
}
