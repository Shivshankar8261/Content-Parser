import React, { useEffect, useState } from 'react';
import { CheckCircle2, Circle, Loader2 } from 'lucide-react';

export default function ProcessingScreen({ onNavigate }: any) {
  const [step, setStep] = useState(0);

  useEffect(() => {
    const timers = [
      setTimeout(() => setStep(1), 500),
      setTimeout(() => setStep(2), 1000),
      setTimeout(() => setStep(3), 1500),
      setTimeout(() => setStep(4), 2000),
    ];
    return () => timers.forEach(clearTimeout);
  }, []);

  const steps = [
    { title: 'Document Validation', desc: 'Integrity check and format verification' },
    { title: 'Text Extraction', desc: 'OCR and RAW text layer extraction' },
    { title: 'Metadata Detection', desc: 'Identifying authors, dates, and context' },
    { title: 'Keyword Analysis', desc: 'Semantic mapping and frequency calculation' },
    { title: 'Course Structure Generation', desc: 'Synthesizing final curriculum layout' },
  ];

  return (
    <div className="max-w-2xl mx-auto">
      <div className="bg-white rounded-xl border border-slate-200 shadow-sm p-8">
        <div className="mb-8">
          <div className="flex justify-between items-end mb-2">
            <div>
              <p className="text-blue-600 font-semibold text-sm uppercase tracking-wider">Status</p>
              <h2 className="text-2xl font-bold text-slate-900">Analyzing Content...</h2>
            </div>
            <p className="text-blue-600 text-2xl font-bold">{Math.min(100, Math.round((step / 4) * 100))}%</p>
          </div>
          <div className="w-full bg-slate-100 rounded-full h-3 overflow-hidden">
            <div 
              className="bg-blue-600 h-full rounded-full transition-all duration-500 ease-out" 
              style={{ width: `${(step / 4) * 100}%` }}
            ></div>
          </div>
        </div>

        <div className="space-y-6 relative">
          <div className="absolute left-5 top-5 bottom-5 w-0.5 bg-slate-100"></div>
          
          {steps.map((s, i) => {
            const isCompleted = i < step;
            const isCurrent = i === step;
            
            return (
              <div key={i} className={`relative flex items-start gap-4 ${isCompleted || isCurrent ? 'opacity-100' : 'opacity-40'}`}>
                <div className={`z-10 flex h-10 w-10 shrink-0 items-center justify-center rounded-full shadow-sm ${
                  isCompleted ? 'bg-emerald-500 text-white' : 
                  isCurrent ? 'bg-blue-600 text-white ring-4 ring-blue-100' : 
                  'bg-slate-100 text-slate-400'
                }`}>
                  {isCompleted ? <CheckCircle2 size={20} /> : 
                   isCurrent ? <Loader2 size={20} className="animate-spin" /> : 
                   <Circle size={20} />}
                </div>
                <div className="pt-2">
                  <h4 className={`font-bold ${isCurrent ? 'text-blue-600' : 'text-slate-900'}`}>{s.title}</h4>
                  <p className="text-sm text-slate-500 mt-0.5">{s.desc}</p>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}
