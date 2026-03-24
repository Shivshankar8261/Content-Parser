import React, { useState } from 'react';
import { ChevronDown, ChevronRight, Edit2, GripVertical, Plus, PlayCircle } from 'lucide-react';

export default function CourseBuilderScreen({ data, setData, onNavigate, onEditLesson }: any) {
  if (!data) return null;

  const [expandedChapters, setExpandedChapters] = useState<Record<string, boolean>>(
    data.chapters.reduce((acc: any, c: any) => ({ ...acc, [c.id]: true }), {})
  );

  const toggleChapter = (id: string) => {
    setExpandedChapters(prev => ({ ...prev, [id]: !prev[id] }));
  };

  const addNewChapter = () => {
    const newChapter = {
      id: `chapter-${Date.now()}`,
      title: 'New Chapter',
      lessons: []
    };
    setData({
      ...data,
      chapters: [...data.chapters, newChapter]
    });
    setExpandedChapters(prev => ({ ...prev, [newChapter.id]: true }));
  };

  const addNewLesson = (chapterId: string) => {
    const newLesson = {
      id: `lesson-${Date.now()}`,
      title: 'New Lesson',
      content: ''
    };
    setData({
      ...data,
      chapters: data.chapters.map((c: any) => 
        c.id === chapterId ? { ...c, lessons: [...c.lessons, newLesson] } : c
      )
    });
  };

  const editChapterTitle = (chapterId: string, currentTitle: string) => {
    const newTitle = prompt('Enter new chapter title:', currentTitle);
    if (newTitle && newTitle.trim() !== '') {
      setData({
        ...data,
        chapters: data.chapters.map((c: any) => 
          c.id === chapterId ? { ...c, title: newTitle.trim() } : c
        )
      });
    }
  };

  return (
    <div className="max-w-3xl mx-auto space-y-6">
      <div className="flex justify-between items-center">
        <div>
          <p className="text-xs font-bold uppercase tracking-wider text-blue-600 mb-1">Active Course</p>
          <h1 className="text-2xl font-bold text-slate-900">{data.courseTitle}</h1>
          <p className="text-sm text-slate-500 mt-1">Parsed from: {data.filename}</p>
        </div>
        <button 
          onClick={() => onNavigate('report')}
          className="bg-orange-500 hover:bg-orange-600 text-white px-6 py-2 rounded-lg font-medium transition-colors shadow-sm"
        >
          Generate Report
        </button>
      </div>

      <div className="bg-blue-50 border border-blue-100 rounded-lg p-3 flex items-center gap-2 text-blue-700 text-sm">
        <span className="material-symbols-outlined text-sm">info</span>
        Tap chapters to expand. Click edit to modify lesson content.
      </div>

      <div className="space-y-4">
        {data.chapters.map((chapter: any, index: number) => (
          <div key={chapter.id} className="bg-white border border-slate-200 rounded-xl shadow-sm overflow-hidden">
            <div 
              className="flex items-center justify-between p-4 cursor-pointer hover:bg-slate-50 transition-colors"
              onClick={() => toggleChapter(chapter.id)}
            >
              <div className="flex items-center gap-3">
                <button className="text-slate-400">
                  {expandedChapters[chapter.id] ? <ChevronDown size={20} /> : <ChevronRight size={20} />}
                </button>
                <div>
                  <span className="text-xs font-semibold text-blue-600">Chapter {index + 1}</span>
                  <h3 className="text-slate-900 font-bold">{chapter.title}</h3>
                </div>
              </div>
              <div className="flex items-center gap-2">
                <button 
                  className="p-1.5 text-slate-400 hover:text-blue-600 hover:bg-blue-50 rounded transition-colors" 
                  onClick={(e) => { e.stopPropagation(); editChapterTitle(chapter.id, chapter.title); }}
                >
                  <Edit2 size={16} />
                </button>
                <GripVertical size={18} className="text-slate-300 cursor-grab" />
              </div>
            </div>

            {expandedChapters[chapter.id] && (
              <div className="px-4 pb-4 bg-slate-50/50 space-y-2 border-t border-slate-100 pt-4">
                {chapter.lessons.map((lesson: any) => (
                  <div key={lesson.id} className="flex items-center justify-between p-3 bg-white border border-slate-200 rounded-lg shadow-sm hover:border-blue-300 transition-colors">
                    <div className="flex items-center gap-3">
                      <PlayCircle size={18} className="text-slate-400" />
                      <p className="text-slate-700 text-sm font-medium">{lesson.title}</p>
                    </div>
                    <div className="flex items-center gap-2">
                      <button 
                        onClick={() => onEditLesson(chapter.id, lesson)}
                        className="p-1.5 text-slate-400 hover:text-blue-600 hover:bg-blue-50 rounded transition-colors"
                      >
                        <Edit2 size={16} />
                      </button>
                      <GripVertical size={16} className="text-slate-300 cursor-grab" />
                    </div>
                  </div>
                ))}
                <button 
                  onClick={() => addNewLesson(chapter.id)}
                  className="w-full mt-2 flex items-center justify-center gap-2 p-2.5 border-2 border-dashed border-slate-200 rounded-lg text-slate-500 hover:bg-blue-50 hover:border-blue-300 hover:text-blue-600 transition-all text-xs font-bold uppercase tracking-wide"
                >
                  <Plus size={16} /> Add New Lesson
                </button>
              </div>
            )}
          </div>
        ))}

        <button 
          onClick={addNewChapter}
          className="w-full flex items-center justify-center gap-2 p-4 bg-blue-50 border-2 border-dashed border-blue-200 rounded-xl text-blue-600 hover:bg-blue-100 transition-all text-sm font-bold uppercase tracking-wider"
        >
          <Plus size={20} /> Add New Chapter
        </button>
      </div>
    </div>
  );
}
