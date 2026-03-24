import React, { useState, useRef } from 'react';
import { UploadCloud, File, X, AlertCircle } from 'lucide-react';
import { parseFile } from '../utils/parser';

export default function UploadScreen({ onNavigate, setParsedData }: any) {
  const [dragActive, setDragActive] = useState(false);
  const [file, setFile] = useState<File | null>(null);
  const [error, setError] = useState('');
  const inputRef = useRef<HTMLInputElement>(null);

  const handleDrag = (e: React.DragEvent) => {
    e.preventDefault();
    e.stopPropagation();
    if (e.type === "dragenter" || e.type === "dragover") {
      setDragActive(true);
    } else if (e.type === "dragleave") {
      setDragActive(false);
    }
  };

  const validateFile = (file: File) => {
    const validTypes = ['application/pdf', 'text/plain', 'text/markdown'];
    const validExts = ['.pdf', '.txt', '.md'];
    const isValid = validTypes.includes(file.type) || validExts.some(ext => file.name.toLowerCase().endsWith(ext));
    
    if (!isValid) {
      setError('Unsupported file type. Please upload PDF, TXT, or Markdown.');
      return false;
    }
    setError('');
    return true;
  };

  const handleDrop = (e: React.DragEvent) => {
    e.preventDefault();
    e.stopPropagation();
    setDragActive(false);
    if (e.dataTransfer.files && e.dataTransfer.files[0]) {
      const droppedFile = e.dataTransfer.files[0];
      if (validateFile(droppedFile)) {
        setFile(droppedFile);
      }
    }
  };

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    e.preventDefault();
    if (e.target.files && e.target.files[0]) {
      const selectedFile = e.target.files[0];
      if (validateFile(selectedFile)) {
        setFile(selectedFile);
      }
    }
  };

  const handleAnalyze = async () => {
    if (!file) return;
    onNavigate('processing');
    
    try {
      // Simulate processing time
      await new Promise(r => setTimeout(r, 2000));
      const data = await parseFile(file);
      setParsedData(data);
      onNavigate('analysis');
    } catch (err) {
      console.error(err);
      setError('Failed to parse file.');
      onNavigate('upload');
    }
  };

  return (
    <div className="max-w-3xl mx-auto">
      <div className="bg-white rounded-xl border border-slate-200 shadow-sm p-8">
        <div className="text-center mb-8">
          <h2 className="text-2xl font-bold text-slate-900">Upload Document</h2>
          <p className="text-slate-500 mt-2">Convert your files into structured learning hierarchies.</p>
        </div>

        <div 
          className={`relative border-2 border-dashed rounded-xl p-12 text-center transition-colors ${
            dragActive ? 'border-blue-500 bg-blue-50' : 'border-slate-300 hover:border-blue-400 bg-slate-50'
          }`}
          onDragEnter={handleDrag}
          onDragLeave={handleDrag}
          onDragOver={handleDrag}
          onDrop={handleDrop}
        >
          <input 
            ref={inputRef}
            type="file" 
            className="hidden" 
            accept=".pdf,.txt,.md"
            onChange={handleChange}
          />
          
          {!file ? (
            <div className="flex flex-col items-center">
              <div className="w-16 h-16 bg-blue-100 text-blue-600 rounded-full flex items-center justify-center mb-4">
                <UploadCloud size={32} />
              </div>
              <p className="text-lg font-medium text-slate-700">Drag and drop your files here</p>
              <p className="text-slate-500 mt-1 mb-6">or click to browse from your device</p>
              <button 
                onClick={() => inputRef.current?.click()}
                className="bg-white border border-slate-300 text-slate-700 px-6 py-2 rounded-lg font-medium hover:bg-slate-50 transition-colors shadow-sm"
              >
                Browse Files
              </button>
              <div className="flex gap-3 mt-6">
                <span className="px-3 py-1 bg-white border border-slate-200 rounded-full text-xs font-medium text-slate-500">PDF</span>
                <span className="px-3 py-1 bg-white border border-slate-200 rounded-full text-xs font-medium text-slate-500">Markdown</span>
                <span className="px-3 py-1 bg-white border border-slate-200 rounded-full text-xs font-medium text-slate-500">TXT</span>
              </div>
            </div>
          ) : (
            <div className="flex flex-col items-center">
              <div className="w-16 h-16 bg-emerald-100 text-emerald-600 rounded-full flex items-center justify-center mb-4">
                <File size={32} />
              </div>
              <p className="text-lg font-medium text-slate-900">{file.name}</p>
              <p className="text-slate-500 mt-1 mb-6">{(file.size / 1024 / 1024).toFixed(2)} MB</p>
              <button 
                onClick={() => setFile(null)}
                className="text-red-500 hover:text-red-600 font-medium flex items-center gap-1"
              >
                <X size={16} /> Remove file
              </button>
            </div>
          )}
        </div>

        {error && (
          <div className="mt-4 p-4 bg-red-50 border border-red-200 rounded-lg flex items-start gap-3 text-red-700">
            <AlertCircle size={20} className="shrink-0 mt-0.5" />
            <p className="text-sm">{error}</p>
          </div>
        )}

        <div className="mt-8 flex justify-end">
          <button 
            onClick={handleAnalyze}
            disabled={!file}
            className={`px-8 py-3 rounded-lg font-bold flex items-center gap-2 transition-all shadow-sm ${
              file 
                ? 'bg-blue-600 hover:bg-blue-700 text-white' 
                : 'bg-slate-100 text-slate-400 cursor-not-allowed'
            }`}
          >
            Analyze Document
          </button>
        </div>
      </div>
    </div>
  );
}
