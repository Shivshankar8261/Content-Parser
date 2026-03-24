export interface Lesson {
  id: string;
  title: string;
  content: string;
}

export interface Chapter {
  id: string;
  title: string;
  lessons: Lesson[];
}

export interface Keyword {
  word: string;
  count: number;
  relevance: 'High' | 'Medium' | 'Low';
}

export interface ParsedData {
  filename: string;
  courseTitle: string;
  chapters: Chapter[];
  keywords: Keyword[];
  rawText: string;
}
