import React from 'react';
import { Download, FileText, BarChart2, BookOpen, FileJson, FileCode } from 'lucide-react';

export default function ReportScreen({ data }: any) {
  if (!data) return null;

  const totalLessons = data.chapters.reduce((acc: number, c: any) => acc + c.lessons.length, 0);

  const downloadFile = (content: string, filename: string, contentType: string) => {
    const blob = new Blob([content], { type: contentType });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = filename;
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    URL.revokeObjectURL(url);
  };

  const exportJSON = () => {
    downloadFile(JSON.stringify(data, null, 2), `${data.courseTitle.replace(/\s+/g, '_')}_data.json`, 'application/json');
  };

  const exportCSV = () => {
    // Export keywords as CSV
    const headers = ['Keyword', 'Count', 'Relevance'];
    const rows = data.keywords.map((kw: any) => `${kw.word},${kw.count},${kw.relevance}`);
    const csvContent = [headers.join(','), ...rows].join('\n');
    downloadFile(csvContent, `${data.courseTitle.replace(/\s+/g, '_')}_keywords.csv`, 'text/csv');
  };

  const exportTextSummary = () => {
    let summary = `Course Title: ${data.courseTitle}\n`;
    summary += `Source File: ${data.filename}\n\n`;
    
    summary += `--- COURSE STRUCTURE ---\n`;
    data.chapters.forEach((chapter: any, i: number) => {
      summary += `\nChapter ${i + 1}: ${chapter.title}\n`;
      chapter.lessons.forEach((lesson: any, j: number) => {
        summary += `  Lesson ${i + 1}.${j + 1}: ${lesson.title}\n`;
      });
    });

    summary += `\n--- TOP KEYWORDS ---\n`;
    data.keywords.slice(0, 10).forEach((kw: any) => {
      summary += `- ${kw.word} (${kw.count} occurrences)\n`;
    });

    downloadFile(summary, `${data.courseTitle.replace(/\s+/g, '_')}_summary.txt`, 'text/plain');
  };

  return (
    <div className="max-w-4xl mx-auto space-y-8">
      <div className="flex flex-col md:flex-row justify-between items-start md:items-center gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Final Analysis Report</h1>
          <p className="text-sm text-slate-500 mt-1">Summary of parsed content and generated structure.</p>
        </div>
        <div className="flex flex-wrap gap-3">
          <button onClick={exportJSON} className="bg-white border border-slate-200 text-slate-700 px-4 py-2 rounded-lg font-medium hover:bg-slate-50 transition-colors shadow-sm flex items-center gap-2">
            <FileJson size={18} /> JSON
          </button>
          <button onClick={exportCSV} className="bg-white border border-slate-200 text-slate-700 px-4 py-2 rounded-lg font-medium hover:bg-slate-50 transition-colors shadow-sm flex items-center gap-2">
            <FileCode size={18} /> CSV
          </button>
          <button onClick={exportTextSummary} className="bg-blue-600 hover:bg-blue-700 text-white px-6 py-2 rounded-lg font-medium flex items-center gap-2 transition-colors shadow-sm">
            <FileText size={18} /> Text Summary
          </button>
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div className="bg-white p-6 rounded-xl border border-slate-200 shadow-sm">
          <div className="flex items-center gap-3 mb-4">
            <div className="p-2 bg-blue-50 text-blue-600 rounded-lg"><FileText size={20} /></div>
            <h3 className="font-bold text-slate-800">Source</h3>
          </div>
          <p className="text-sm text-slate-500 mb-1">File Name</p>
          <p className="font-medium text-slate-900 truncate">{data.filename}</p>
        </div>
        <div className="bg-white p-6 rounded-xl border border-slate-200 shadow-sm">
          <div className="flex items-center gap-3 mb-4">
            <div className="p-2 bg-emerald-50 text-emerald-600 rounded-lg"><BookOpen size={20} /></div>
            <h3 className="font-bold text-slate-800">Structure</h3>
          </div>
          <div className="flex justify-between">
            <div>
              <p className="text-sm text-slate-500 mb-1">Chapters</p>
              <p className="font-medium text-slate-900">{data.chapters.length}</p>
            </div>
            <div>
              <p className="text-sm text-slate-500 mb-1">Lessons</p>
              <p className="font-medium text-slate-900">{totalLessons}</p>
            </div>
          </div>
        </div>
        <div className="bg-white p-6 rounded-xl border border-slate-200 shadow-sm">
          <div className="flex items-center gap-3 mb-4">
            <div className="p-2 bg-purple-50 text-purple-600 rounded-lg"><BarChart2 size={20} /></div>
            <h3 className="font-bold text-slate-800">Keywords</h3>
          </div>
          <p className="text-sm text-slate-500 mb-1">Top Keyword</p>
          <p className="font-medium text-slate-900">{data.keywords[0]?.word || 'N/A'}</p>
        </div>
      </div>

      <div className="bg-white rounded-xl border border-slate-200 shadow-sm overflow-hidden">
        <div className="px-6 py-4 border-b border-slate-200 bg-slate-50">
          <h2 className="text-lg font-bold text-slate-800">Course Outline</h2>
        </div>
        <div className="p-6 space-y-6">
          {data.chapters.map((chapter: any, index: number) => (
            <div key={chapter.id} className="relative">
              {index !== data.chapters.length - 1 && (
                <div className="absolute left-4 top-10 bottom-[-24px] w-px bg-slate-200"></div>
              )}
              <div className="flex gap-4">
                <div className="w-8 h-8 rounded-full bg-blue-100 text-blue-700 flex items-center justify-center font-bold text-sm shrink-0 z-10 ring-4 ring-white">
                  {index + 1}
                </div>
                <div className="pt-1 w-full">
                  <h3 className="font-bold text-slate-900 text-lg">{chapter.title}</h3>
                  <div className="mt-3 space-y-2">
                    {chapter.lessons.map((lesson: any, lIndex: number) => (
                      <div key={lesson.id} className="flex items-center gap-3 p-3 bg-slate-50 rounded-lg border border-slate-100">
                        <span className="text-xs font-bold text-slate-400 w-5">{index + 1}.{lIndex + 1}</span>
                        <p className="text-sm font-medium text-slate-700">{lesson.title}</p>
                      </div>
                    ))}
                  </div>
                </div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
