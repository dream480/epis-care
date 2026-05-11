package com.episcare.servlet;

import com.episcare.dao.HealthRecordDao;
import com.episcare.dao.MedicationDao;
import com.episcare.model.HealthRecord;
import com.episcare.model.User;
import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.OutputStream;
import java.util.List;

public class ReportPdfServlet extends HttpServlet {

    private final HealthRecordDao healthDao = new HealthRecordDao();
    private final MedicationDao   medDao    = new MedicationDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = (User) req.getSession().getAttribute("loginUser");

        resp.setContentType("application/pdf");
        resp.setHeader("Content-Disposition", "attachment; filename=\"epis-care-report.pdf\"");

        try (OutputStream out = resp.getOutputStream()) {
            Document doc = new Document(PageSize.A4, 50, 50, 60, 60);
            PdfWriter.getInstance(doc, out);
            doc.open();

            // 한글 폰트 (iText 내장 CJK 폰트)
            BaseFont baseFont = BaseFont.createFont(
                    "HYGoThic-Medium", "UniKS-UCS2-H", BaseFont.NOT_EMBEDDED);
            Font titleFont  = new Font(baseFont, 20, Font.BOLD,  new BaseColor(22, 34, 63));
            Font headFont   = new Font(baseFont, 13, Font.BOLD,  new BaseColor(22, 34, 63));
            Font bodyFont   = new Font(baseFont, 10, Font.NORMAL, BaseColor.DARK_GRAY);
            Font labelFont  = new Font(baseFont, 9,  Font.NORMAL, BaseColor.GRAY);

            // 제목
            Paragraph title = new Paragraph("EPIS care 월간 건강 리포트", titleFont);
            title.setAlignment(Element.ALIGN_CENTER);
            title.setSpacingAfter(6);
            doc.add(title);

            Paragraph sub = new Paragraph("환자명: " + user.getName(), bodyFont);
            sub.setAlignment(Element.ALIGN_CENTER);
            sub.setSpacingAfter(20);
            doc.add(sub);

            // 복약률
            String medRate = medDao.medRateThisMonth(user.getId());
            addSection(doc, "이번 달 복약률", headFont);
            doc.add(new Paragraph("  " + medRate, bodyFont));
            doc.add(Chunk.NEWLINE);

            // 건강 기록 표
            List<HealthRecord> records = healthDao.findByUserId(user.getId(), 10);
            addSection(doc, "최근 건강 기록 (최대 10건)", headFont);

            if (records.isEmpty()) {
                doc.add(new Paragraph("  기록이 없습니다.", bodyFont));
            } else {
                PdfPTable table = new PdfPTable(5);
                table.setWidthPercentage(100);
                table.setSpacingBefore(8);
                table.setWidths(new float[]{2.5f, 2f, 1f, 1f, 1f});

                addTableHeader(table, baseFont, "날짜", "기분", "VAS", "피로", "통증");
                for (HealthRecord r : records) {
                    addTableCell(table, bodyFont, r.getDate());
                    addTableCell(table, bodyFont, nvl(r.getFeeling(), "-"));
                    addTableCell(table, bodyFont, String.valueOf(r.getVas()));
                    addTableCell(table, bodyFont, String.valueOf(r.getFatigue()));
                    addTableCell(table, bodyFont, String.valueOf(r.getPain()));
                }
                doc.add(table);
            }

            doc.add(Chunk.NEWLINE);
            addSection(doc, "AI 진료 메모", headFont);
            doc.add(new Paragraph("  피로감 증가와 수면 상태, 약 복용 후 변화를 다음 진료 때 상담해보세요.", bodyFont));

            doc.add(Chunk.NEWLINE);
            doc.add(new Paragraph("본 리포트는 EPIS care Premium에서 자동 생성되었습니다.", labelFont));

            doc.close();
        } catch (Exception e) {
            throw new ServletException("PDF 생성 실패: " + e.getMessage(), e);
        }
    }

    private void addSection(Document doc, String text, Font font) throws DocumentException {
        Paragraph p = new Paragraph(text, font);
        p.setSpacingBefore(14);
        p.setSpacingAfter(4);
        doc.add(p);
    }

    private void addTableHeader(PdfPTable table, BaseFont bf, String... headers) {
        Font f = new Font(bf, 9, Font.BOLD, BaseColor.WHITE);
        for (String h : headers) {
            PdfPCell cell = new PdfPCell(new Phrase(h, f));
            cell.setBackgroundColor(new BaseColor(22, 34, 63));
            cell.setPadding(6);
            table.addCell(cell);
        }
    }

    private void addTableCell(PdfPTable table, Font font, String text) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font));
        cell.setPadding(5);
        table.addCell(cell);
    }

    private String nvl(String s, String def) { return s != null && !s.isBlank() ? s : def; }
}
