import React, { useState, useRef } from 'react';
import { Save, X, Image as ImageIcon, Bold, Italic, List, Link as LinkIcon, Mic } from 'lucide-react';

export default function LessonEditorScreen({ lesson, onSave, onCancel }: any) {
  const [title, setTitle] = useState(lesson?.title || '');
  const [content, setContent] = useState(lesson?.content || '');
  const textareaRef = useRef<HTMLTextAreaElement>(null);

  if (!lesson) return null;

  const insertText = (before: string, after: string = '') => {
    if (!textareaRef.current) return;
    const start = textareaRef.current.selectionStart;
    const end = textareaRef.current.selectionEnd;
    const selectedText = content.substring(start, end);
    const newContent = content.substring(0, start) + before + selectedText + after + content.substring(end);
    setContent(newContent);
    
    // Set focus back to textarea after state update
    setTimeout(() => {
      if (textareaRef.current) {
        textareaRef.current.focus();
        textareaRef.current.setSelectionRange(start + before.length, end + before.length);
      }
    }, 0);
  };

  return (
    <div className="max-w-4xl mx-auto space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Edit Lesson</h1>
          <p className="text-sm text-slate-500 mt-1">Make changes to the extracted content.</p>
        </div>
        <div className="flex items-center gap-3">
          <button 
            onClick={onCancel}
            className="text-slate-500 hover:text-slate-700 font-medium px-4 py-2"
          >
            Cancel
          </button>
          <button 
            onClick={() => onSave({ ...lesson, title, content })}
            className="bg-blue-600 hover:bg-blue-700 text-white px-6 py-2 rounded-lg font-medium flex items-center gap-2 transition-colors shadow-sm"
          >
            <Save size={18} />
            Save Changes
          </button>
        </div>
      </div>

      <div className="bg-white rounded-xl border border-slate-200 shadow-sm overflow-hidden">
        <div className="relative h-48 bg-slate-800 overflow-hidden">
          <div className="absolute inset-0 opacity-50 bg-[url('https://images.unsplash.com/photo-1516321318423-f06f85e504b3?q=80&w=2070&auto=format&fit=crop')] bg-cover bg-center"></div>
          <div className="absolute bottom-4 left-4 right-4 flex justify-between items-end">
            <span className="bg-blue-600 text-white text-xs font-bold uppercase tracking-wider px-3 py-1.5 rounded-md">
              Cover Image
            </span>
            <button 
              onClick={() => alert('Change cover image functionality would open a file picker here.')}
              className="bg-white/20 hover:bg-white/30 backdrop-blur-md text-white px-4 py-2 rounded-lg text-sm font-medium flex items-center gap-2 transition-colors"
            >
              <ImageIcon size={16} />
              Change Cover
            </button>
          </div>
        </div>

        <div className="p-6 md:p-8 space-y-6">
          <div>
            <label className="block text-sm font-semibold text-slate-700 mb-2">Lesson Title</label>
            <input 
              type="text" 
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              className="w-full bg-slate-50 border border-slate-200 rounded-lg px-4 py-3 focus:ring-2 focus:ring-blue-500 focus:border-transparent outline-none transition-all text-lg font-medium text-slate-900"
            />
          </div>

          <div>
            <label className="block text-sm font-semibold text-slate-700 mb-2">Lesson Content</label>
            <div className="border border-slate-200 rounded-lg overflow-hidden focus-within:ring-2 focus-within:ring-blue-500 focus-within:border-transparent transition-all">
              <div className="flex items-center gap-1 px-3 py-2 bg-slate-50 border-b border-slate-200">
                <button onClick={() => insertText('**', '**')} className="p-1.5 text-slate-500 hover:bg-slate-200 rounded transition-colors"><Bold size={16} /></button>
                <button onClick={() => insertText('*', '*')} className="p-1.5 text-slate-500 hover:bg-slate-200 rounded transition-colors"><Italic size={16} /></button>
                <button onClick={() => insertText('- ')} className="p-1.5 text-slate-500 hover:bg-slate-200 rounded transition-colors"><List size={16} /></button>
                <button onClick={() => insertText('[', '](url)')} className="p-1.5 text-slate-500 hover:bg-slate-200 rounded transition-colors"><LinkIcon size={16} /></button>
                <div className="w-px h-4 bg-slate-300 mx-1"></div>
                <button onClick={() => alert('Voice dictation would start here.')} className="p-1.5 text-slate-500 hover:bg-slate-200 rounded transition-colors"><Mic size={16} /></button>
              </div>
              <textarea 
                ref={textareaRef}
                value={content}
                onChange={(e) => setContent(e.target.value)}
                className="w-full h-96 bg-white p-4 focus:outline-none resize-y text-slate-700 leading-relaxed font-sans"
              />
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
