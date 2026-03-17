import React, { useState } from 'react';
import Layout from './components/Layout';
import Dashboard from './screens/Dashboard';
import UploadScreen from './screens/UploadScreen';
import ProcessingScreen from './screens/ProcessingScreen';
import AnalysisScreen from './screens/AnalysisScreen';
import CourseBuilderScreen from './screens/CourseBuilderScreen';
import LessonEditorScreen from './screens/LessonEditorScreen';
import ReportScreen from './screens/ReportScreen';
import SettingsScreen from './screens/SettingsScreen';
import { ParsedData, Lesson, Chapter } from './types';

export default function App() {
  const [currentScreen, setCurrentScreen] = useState('dashboard');
  const [parsedData, setParsedData] = useState<ParsedData | null>(null);
  const [editingLesson, setEditingLesson] = useState<{chapterId: string, lesson: Lesson} | null>(null);

  const navigate = (screen: string) => setCurrentScreen(screen);

  const handleSignOut = () => {
    setParsedData(null);
    setCurrentScreen('dashboard');
  };

  const renderScreen = () => {
    switch (currentScreen) {
      case 'dashboard':
        return <Dashboard onNavigate={navigate} hasData={!!parsedData} />;
      case 'upload':
        return <UploadScreen onNavigate={navigate} setParsedData={setParsedData} />;
      case 'processing':
        return <ProcessingScreen onNavigate={navigate} />;
      case 'analysis':
        return <AnalysisScreen data={parsedData} onNavigate={navigate} />;
      case 'builder':
        return <CourseBuilderScreen data={parsedData} setData={setParsedData} onNavigate={navigate} onEditLesson={(chapterId: string, lesson: Lesson) => {
          setEditingLesson({chapterId, lesson});
          navigate('lesson-editor');
        }} />;
      case 'lesson-editor':
        return <LessonEditorScreen 
          lesson={editingLesson?.lesson} 
          onSave={(updatedLesson: Lesson) => {
            if (parsedData && editingLesson) {
              const newChapters = parsedData.chapters.map(c => {
                if (c.id === editingLesson.chapterId) {
                  return {
                    ...c,
                    lessons: c.lessons.map(l => l.id === updatedLesson.id ? updatedLesson : l)
                  };
                }
                return c;
              });
              setParsedData({...parsedData, chapters: newChapters});
            }
            navigate('builder');
          }}
          onCancel={() => navigate('builder')}
        />;
      case 'report':
        return <ReportScreen data={parsedData} />;
      case 'settings':
        return <SettingsScreen />;
      default:
        return <Dashboard onNavigate={navigate} hasData={!!parsedData} />;
    }
  };

  return (
    <Layout currentScreen={currentScreen} onNavigate={navigate} hasData={!!parsedData} onSignOut={handleSignOut}>
      {renderScreen()}
    </Layout>
  );
}
