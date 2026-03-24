import React from 'react';
import { UploadCloud, FileText, BarChart2, Clock, ArrowRight } from 'lucide-react';

export default function Dashboard({ onNavigate, hasData }: { onNavigate: (s: string) => void, hasData: boolean }) {
  return (
    <div className="space-y-6">
      <div className="flex flex-col md:flex-row justify-between items-start md:items-center gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Welcome back, Jane</h1>
          <p className="text-slate-500 mt-1">Ready to parse some new educational content?</p>
        </div>
        <button 
          onClick={() => onNavigate('upload')}
          className="bg-orange-500 hover:bg-orange-600 text-white px-6 py-2.5 rounded-lg font-medium flex items-center gap-2 transition-colors shadow-sm"
        >
          <UploadCloud size={20} />
          Upload Document
        </button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div className="bg-white p-6 rounded-xl border border-slate-200 shadow-sm flex items-start gap-4">
          <div className="p-3 bg-blue-50 text-blue-600 rounded-lg">
            <FileText size={24} />
          </div>
          <div>
            <p className="text-sm font-medium text-slate-500">Documents Parsed</p>
            <h3 className="text-2xl font-bold text-slate-900 mt-1">24</h3>
          </div>
        </div>
        <div className="bg-white p-6 rounded-xl border border-slate-200 shadow-sm flex items-start gap-4">
          <div className="p-3 bg-emerald-50 text-emerald-600 rounded-lg">
            <BarChart2 size={24} />
          </div>
          <div>
            <p className="text-sm font-medium text-slate-500">Keywords Extracted</p>
            <h3 className="text-2xl font-bold text-slate-900 mt-1">1,432</h3>
          </div>
        </div>
        <div className="bg-white p-6 rounded-xl border border-slate-200 shadow-sm flex items-start gap-4">
          <div className="p-3 bg-purple-50 text-purple-600 rounded-lg">
            <Clock size={24} />
          </div>
          <div>
            <p className="text-sm font-medium text-slate-500">Hours Saved</p>
            <h3 className="text-2xl font-bold text-slate-900 mt-1">18.5</h3>
          </div>
        </div>
      </div>

      <div className="bg-white rounded-xl border border-slate-200 shadow-sm overflow-hidden">
        <div className="px-6 py-4 border-b border-slate-200 flex justify-between items-center">
          <h2 className="text-lg font-semibold text-slate-800">Recent Files</h2>
          <button 
            onClick={() => alert('View all files functionality would open a file browser here.')}
            className="text-blue-600 text-sm font-medium hover:underline"
          >
            View All
          </button>
        </div>
        <div className="divide-y divide-slate-100">
          {hasData && (
            <div className="px-6 py-4 flex items-center justify-between hover:bg-slate-50 transition-colors cursor-pointer" onClick={() => onNavigate('analysis')}>
              <div className="flex items-center gap-4">
                <div className="w-10 h-10 rounded bg-red-50 text-red-500 flex items-center justify-center">
                  <FileText size={20} />
                </div>
                <div>
                  <p className="font-medium text-slate-900">Latest_Upload.pdf</p>
                  <p className="text-xs text-slate-500">Parsed just now</p>
                </div>
              </div>
              <button className="text-slate-400 hover:text-blue-600">
                <ArrowRight size={20} />
              </button>
            </div>
          )}
          <div className="px-6 py-4 flex items-center justify-between hover:bg-slate-50 transition-colors">
            <div className="flex items-center gap-4">
              <div className="w-10 h-10 rounded bg-blue-50 text-blue-500 flex items-center justify-center">
                <FileText size={20} />
              </div>
              <div>
                <p className="font-medium text-slate-900">Machine_Learning_Basics.md</p>
                <p className="text-xs text-slate-500">Parsed 2 days ago</p>
              </div>
            </div>
            <button className="text-slate-400 hover:text-blue-600">
              <ArrowRight size={20} />
            </button>
          </div>
          <div className="px-6 py-4 flex items-center justify-between hover:bg-slate-50 transition-colors">
            <div className="flex items-center gap-4">
              <div className="w-10 h-10 rounded bg-slate-100 text-slate-500 flex items-center justify-center">
                <FileText size={20} />
              </div>
              <div>
                <p className="font-medium text-slate-900">History_101_Notes.txt</p>
                <p className="text-xs text-slate-500">Parsed 1 week ago</p>
              </div>
            </div>
            <button className="text-slate-400 hover:text-blue-600">
              <ArrowRight size={20} />
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
