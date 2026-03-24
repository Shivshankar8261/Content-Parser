import { ParsedData, Chapter, Lesson, Keyword } from '../types';
import * as pdfjsLib from 'pdfjs-dist';

// Set up the worker for pdf.js
pdfjsLib.GlobalWorkerOptions.workerSrc = `//cdnjs.cloudflare.com/ajax/libs/pdf.js/${pdfjsLib.version}/pdf.worker.min.mjs`;

const STOP_WORDS = new Set(['the', 'is', 'at', 'which', 'on', 'and', 'a', 'an', 'to', 'in', 'of', 'for', 'with', 'as', 'by', 'this', 'that', 'it', 'are', 'be', 'or', 'from', 'can', 'your', 'you', 'will', 'all', 'we', 'our', 'not', 'have', 'has', 'but', 'they', 'their', 'what', 'how', 'when', 'where', 'why']);

export async function parseFile(file: File): Promise<ParsedData> {
  if (file.type === 'application/pdf' || file.name.toLowerCase().endsWith('.pdf')) {
    const text = await extractTextFromPDF(file);
    return processText(text, file.name);
  }

  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    
    reader.onload = (e) => {
      const text = e.target?.result as string;
      const parsed = processText(text, file.name);
      resolve(parsed);
    };

    reader.onerror = () => reject(new Error('Failed to read file'));
    
    reader.readAsText(file);
  });
}

async function extractTextFromPDF(file: File): Promise<string> {
  try {
    const arrayBuffer = await file.arrayBuffer();
    const pdf = await pdfjsLib.getDocument({ data: arrayBuffer }).promise;
    let fullText = '';

    for (let i = 1; i <= pdf.numPages; i++) {
      const page = await pdf.getPage(i);
      const textContent = await page.getTextContent();
      const pageText = textContent.items.map((item: any) => item.str).join(' ');
      fullText += pageText + '\n\n';
    }

    return fullText;
  } catch (error) {
    console.error('Error parsing PDF:', error);
    return generateMockPDFText(file.name);
  }
}

function generateMockPDFText(filename: string) {
  return `
# ${filename.replace('.pdf', '')}
## Introduction to the Topic
This is a simulated extraction from a PDF document. PDF parsing in the browser requires complex libraries like pdf.js.
For this prototype, we are using a heuristic fallback to demonstrate the flow.
## Core Concepts
The main ideas revolve around structured learning and automated parsing.
We can extract keywords like artificial intelligence, machine learning, and data science.
## Advanced Applications
Applying these concepts requires deep understanding of neural networks and optimization algorithms.
  `;
}

function processText(text: string, filename: string): ParsedData {
  const lines = text.split('\n').map(l => l.trim()).filter(l => l.length > 0);
  
  let courseTitle = filename.replace(/\.[^/.]+$/, "");
  const chapters: Chapter[] = [];
  let currentChapter: Chapter | null = null;
  let currentLesson: Lesson | null = null;

  const words: string[] = [];

  lines.forEach(line => {
    // Extract words
    const lineWords = line.toLowerCase().replace(/[^a-z0-9\s]/g, '').split(/\s+/);
    lineWords.forEach(w => {
      if (w.length > 4 && !STOP_WORDS.has(w)) {
        words.push(w);
      }
    });

    // Heuristic structure
    const isHeading1 = line.startsWith('# ') || (line === line.toUpperCase() && line.length > 5 && line.length < 50);
    const isHeading2 = line.startsWith('## ') || (line.match(/^[0-9]+\./) && line.length < 60);

    if (isHeading1) {
      if (!courseTitle || courseTitle === filename.replace(/\.[^/.]+$/, "")) {
        courseTitle = line.replace(/^#\s*/, '');
      } else {
        currentChapter = { id: crypto.randomUUID(), title: line.replace(/^#+\s*/, ''), lessons: [] };
        chapters.push(currentChapter);
        currentLesson = null;
      }
    } else if (isHeading2) {
      if (!currentChapter) {
        currentChapter = { id: crypto.randomUUID(), title: 'General Overview', lessons: [] };
        chapters.push(currentChapter);
      }
      currentLesson = { id: crypto.randomUUID(), title: line.replace(/^##\s*/, '').replace(/^[0-9]+\.\s*/, ''), content: '' };
      currentChapter.lessons.push(currentLesson);
    } else {
      if (!currentChapter) {
        currentChapter = { id: crypto.randomUUID(), title: 'Introduction', lessons: [] };
        chapters.push(currentChapter);
      }
      if (!currentLesson) {
        currentLesson = { id: crypto.randomUUID(), title: 'Basic Concepts', content: '' };
        currentChapter.lessons.push(currentLesson);
      }
      currentLesson.content += line + '\n\n';
    }
  });

  // Keyword frequency
  const wordCounts: Record<string, number> = {};
  words.forEach(w => {
    wordCounts[w] = (wordCounts[w] || 0) + 1;
  });

  const keywords: Keyword[] = Object.entries(wordCounts)
    .map(([word, count]) => {
      let relevance: 'High' | 'Medium' | 'Low' = 'Low';
      if (count > 5) relevance = 'High';
      else if (count > 2) relevance = 'Medium';
      
      return { 
        word: word.charAt(0).toUpperCase() + word.slice(1), 
        count, 
        relevance 
      };
    })
    .sort((a, b) => b.count - a.count)
    .slice(0, 15);

  return {
    filename,
    courseTitle,
    chapters,
    keywords,
    rawText: text
  };
}
