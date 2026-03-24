import React from 'react';
import { Download } from 'lucide-react';

export default function AnalysisScreen({ data, onNavigate }: any) {
  if (!data) return null;

  const maxCount = Math.max(...data.keywords.map((k: any) => k.count));

  return (
    <div className="space-y-6">
      <div className="flex justify-between items-center">
        <h1 className="text-2xl font-bold text-slate-900">Content Analysis</h1>
        <button 
          onClick={() => onNavigate('builder')}
          className="bg-blue-600 hover:bg-blue-700 text-white px-6 py-2 rounded-lg font-medium transition-colors shadow-sm"
        >
          View Course Structure
        </button>
      </div>

      <div className="bg-white rounded-xl border border-slate-200 shadow-sm overflow-hidden">
        <div className="px-6 py-4 border-b border-slate-200 bg-slate-50">
          <h2 className="text-lg font-bold text-slate-800">Metadata Summary</h2>
        </div>
        <div className="p-6 grid grid-cols-1 md:grid-cols-3 gap-6">
          <div>
            <p className="text-sm font-medium text-slate-500 mb-1">Document Title</p>
            <p className="font-semibold text-slate-900">{data.courseTitle}</p>
          </div>
          <div>
            <p className="text-sm font-medium text-slate-500 mb-1">Chapters Detected</p>
            <p className="font-semibold text-slate-900">{data.chapters.length}</p>
          </div>
          <div>
            <p className="text-sm font-medium text-slate-500 mb-1">Total Lessons</p>
            <p className="font-semibold text-slate-900">
              {data.chapters.reduce((acc: number, c: any) => acc + c.lessons.length, 0)}
            </p>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="bg-white rounded-xl border border-slate-200 shadow-sm p-6">
          <h2 className="text-lg font-bold text-slate-800 mb-4">Top Keywords</h2>
          <div className="flex flex-wrap gap-2">
            {data.keywords.slice(0, 10).map((kw: any, i: number) => (
              <span key={i} className="px-3 py-1.5 bg-blue-50 text-blue-700 rounded-full text-sm font-medium border border-blue-100">
                {kw.word} <span className="text-blue-400 ml-1 text-xs">{kw.count}</span>
              </span>
            ))}
          </div>
        </div>

        <div className="bg-white rounded-xl border border-slate-200 shadow-sm p-6">
          <div className="flex justify-between items-center mb-4">
            <h2 className="text-lg font-bold text-slate-800">Keyword Distribution</h2>
            <span className="text-xs text-slate-500">Relative Frequency</span>
          </div>
          <div className="space-y-4">
            {data.keywords.slice(0, 5).map((kw: any, i: number) => (
              <div key={i} className="space-y-1">
                <div className="flex justify-between text-sm font-medium text-slate-700">
                  <span>{kw.word}</span>
                  <span>{Math.round((kw.count / maxCount) * 100)}%</span>
                </div>
                <div className="w-full bg-slate-100 rounded-full h-2">
                  <div 
                    className="bg-blue-600 h-2 rounded-full" 
                    style={{ width: `${(kw.count / maxCount) * 100}%` }}
                  ></div>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      <div className="bg-white rounded-xl border border-slate-200 shadow-sm overflow-hidden">
        <div className="px-6 py-4 border-b border-slate-200 flex justify-between items-center">
          <h2 className="text-lg font-bold text-slate-800">Keyword Frequency Table</h2>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse">
            <thead>
              <tr className="bg-slate-50 border-b border-slate-200">
                <th className="px-6 py-3 text-xs font-bold text-slate-500 uppercase tracking-wider">Keyword</th>
                <th className="px-6 py-3 text-xs font-bold text-slate-500 uppercase tracking-wider">Count</th>
                <th className="px-6 py-3 text-xs font-bold text-slate-500 uppercase tracking-wider">Relevance</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {data.keywords.map((kw: any, i: number) => (
                <tr key={i} className="hover:bg-slate-50">
                  <td className="px-6 py-4 text-sm font-semibold text-slate-900">{kw.word}</td>
                  <td className="px-6 py-4 text-sm text-slate-600">{kw.count}</td>
                  <td className="px-6 py-4">
                    <span className={`px-2.5 py-1 text-xs font-bold rounded-md ${
                      kw.relevance === 'High' ? 'bg-emerald-100 text-emerald-700' :
                      kw.relevance === 'Medium' ? 'bg-amber-100 text-amber-700' :
                      'bg-slate-100 text-slate-700'
                    }`}>
                      {kw.relevance}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
