package com.xxl.job.core.log;

import com.xxl.job.core.openapi.executor.dto.LogData;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;

public class XxlJobFileAppenderReadLogTest {

    @Test
    void readLog_isPagedAndBounded(@TempDir Path tempDir) throws IOException {
        Path logFile = tempDir.resolve("1.log");
        StringBuilder content = new StringBuilder();
        for (int i = 1; i <= 2500; i++) {
            content.append("line-").append(i).append('\n');
        }
        Files.writeString(logFile, content.toString(), StandardCharsets.UTF_8);

        LogData first = XxlJobFileAppender.readLog(logFile.toString(), 1);
        assertEquals(1, first.getFromLineNum());
        assertEquals(1000, first.getToLineNum());
        assertFalse(first.isEnd());
        assertEquals(1000L, first.getLogContent().lines().count());

        LogData second = XxlJobFileAppender.readLog(logFile.toString(), first.getToLineNum() + 1);
        assertEquals(1001, second.getFromLineNum());
        assertEquals(2000, second.getToLineNum());
        assertEquals(1000L, second.getLogContent().lines().count());

        LogData third = XxlJobFileAppender.readLog(logFile.toString(), second.getToLineNum() + 1);
        assertEquals(2500, third.getToLineNum());
        assertEquals(500L, third.getLogContent().lines().count());

        LogData empty = XxlJobFileAppender.readLog(logFile.toString(), 3001);
        assertEquals(0, empty.getToLineNum());
        assertEquals(0, empty.getLogContent().length());
    }
}
