package com.xxl.job.core.log;

import com.xxl.job.core.openapi.executor.dto.LogData;
import com.xxl.tool.core.DateTool;
import com.xxl.tool.core.StringTool;
import com.xxl.tool.io.FileTool;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.BufferedReader;
import java.io.File;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Date;
import java.util.List;

/**
 * store trigger log in each log-file
 *
 * @author xuxueli 2016-3-12 19:25:12
 */
public class XxlJobFileAppender {
	private static final Logger logger = LoggerFactory.getLogger(XxlJobFileAppender.class);

	/**
	 * log base path
	 *
	 * strut like:
	 * 	---/
	 * 	---/gluesource/10_1514171108000.js
	 * 	---/callbacklogs/xxl-job-callback-1761412677119.log
	 * 	---/2017-12-25/639.log
	 * 	---/2017-12-25/821.log
	 *
	 */
	private static String logBasePath;
	private static String glueSrcPath;
	private static String callbackLogPath;

	/**
	 * init log path
	 */
	public static void initLogPath(String logPath) throws IOException {
		// init
		if (StringTool.isBlank(logPath)) {
			throw new RuntimeException("xxl-job logPath cannot be empty");
		}
		logBasePath = logPath.trim();

		// mk base dir
		File logPathDir = new File(logBasePath);
        FileTool.createDirectories(logPathDir);
		logBasePath = logPathDir.getPath();

		// mk glue dir
		File glueBaseDir = new File(logPathDir, "gluesource");
        FileTool.createDirectories(glueBaseDir);
		glueSrcPath = glueBaseDir.getPath();

		// mk callback log dir
		File callbackBaseDir = new File(logPathDir, "callbacklogs");
        FileTool.createDirectories(callbackBaseDir);
		callbackLogPath = callbackBaseDir.getPath();
	}
	public static String getLogPath() {
		return logBasePath;
	}
	public static String getGlueSrcPath() {
		return glueSrcPath;
	}
	public static String getCallbackLogPath() {
		return callbackLogPath;
	}

	/**
	 * log filename, like "logPath/yyyy-MM-dd/9999.log"
	 *
	 * @param logId log id
	 * @return      log file name
	 */
	public static String makeLogFileName(Date triggerDate, long logId) {

		// "filePath/yyyy-MM-dd"
		File logFilePath = new File(getLogPath(), DateTool.formatDate(triggerDate));
        try {
            FileTool.createDirectories(logFilePath);
        } catch (IOException e) {
            throw new RuntimeException("XxlJobFileAppender makeLogFileName error, logFilePath:"+ logFilePath.getPath(), e);
        }

        // filePath/yyyy-MM-dd/9999.log
        return logFilePath.getPath()
                .concat(File.separator)
                .concat(String.valueOf(logId))
                .concat(".log");
	}

	/**
	 * append log
	 *
	 * @param logFileName	log file name
	 * @param appendLog		append log
	 */
	public static void appendLog(String logFileName, String appendLog) {

		// valid
		if (StringTool.isBlank(logFileName) || appendLog == null) {
			return;
		}

		// append log
        try {
            FileTool.writeLines(logFileName, List.of(appendLog), true);
        } catch (IOException e) {
            throw new RuntimeException("XxlJobFileAppender appendLog error, logFileName:"+ logFileName, e);
        }
	}

	/**
	 * max lines returned by one readLog request, the admin UI pages through the rest
	 */
	private static final int MAX_READ_LINES = 1000;
	/**
	 * max bytes returned by one readLog request, protects against a single huge file
	 */
	private static final int MAX_READ_BYTES = 1024 * 1024;

	/**
	 * support read log-file
	 *
	 * @param logFileName	log file name
	 * @param fromLineNum	from line num
	 * @return log content
	 */
	public static LogData readLog(String logFileName, final int fromLineNum){

		// valid
		if (StringTool.isBlank(logFileName)) {
            return new LogData(fromLineNum, 0, "readLog fail, logFile not found", true);
		}
		if (!FileTool.exists(logFileName)) {
            return new LogData(fromLineNum, 0, "readLog fail, logFile not exists", true);
		}

		// read data, stream with a bounded window to avoid loading the whole file into memory
        StringBuilder logContentBuilder = new StringBuilder();
        int toLineNum = 0;
        int currentLineNum = 0;
        int readLineCount = 0;

        try (BufferedReader reader = Files.newBufferedReader(Path.of(logFileName), StandardCharsets.UTF_8)) {
            String line;
            while ((line = reader.readLine()) != null) {
                // refresh line num
                currentLineNum++;

                // valid
                if (currentLineNum < fromLineNum) {
                    continue;
                }

                // limit lines / bytes per request
                if (readLineCount >= MAX_READ_LINES || logContentBuilder.length() >= MAX_READ_BYTES) {
                    break;
                }

                // collect line data
                logContentBuilder.append(line).append(System.lineSeparator());      // [from, to], start as 1
                readLineCount++;
                toLineNum = currentLineNum;
            }
        } catch (IOException e) {
            logger.error("XxlJobFileAppender readLog error, logFileName:{}, fromLineNum:{}", logFileName, fromLineNum, e);
        }

		// result
		return new LogData(fromLineNum, toLineNum, logContentBuilder.toString(), false);
	}

}
