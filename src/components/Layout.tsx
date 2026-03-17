import React from 'react';
import { LayoutDashboard, UploadCloud, BarChart2, BookOpen, FileText, Settings, Bell, Menu, LogOut } from 'lucide-react';

interface LayoutProps {
  children: React.ReactNode;
  currentScreen: string;
  onNavigate: (screen: string) => void;
  hasData: boolean;
  onSignOut?: () => void;
}

export default function Layout({ children, currentScreen, onNavigate, hasData, onSignOut }: LayoutProps) {
  const [sidebarOpen, setSidebarOpen] = React.useState(false);

  const navItems = [
    { id: 'dashboard', label: 'Dashboard', icon: LayoutDashboard, always: true },
    { id: 'upload', label: 'Upload & Parse', icon: UploadCloud, always: true },
    { id: 'analysis', label: 'Analysis', icon: BarChart2, always: false },
    { id: 'builder', label: 'Course Builder', icon: BookOpen, always: false },
    { id: 'report', label: 'Reports', icon: FileText, always: false },
  ];

  return (
    <div className="min-h-screen bg-slate-50 flex flex-col md:flex-row font-sans text-slate-900">
      {/* Mobile Header */}
      <header className="md:hidden bg-white border-b border-slate-200 p-4 flex items-center justify-between sticky top-0 z-20">
        <div className="flex items-center gap-3">
          <button onClick={() => setSidebarOpen(!sidebarOpen)} className="p-2 -ml-2 text-slate-600">
            <Menu size={24} />
          </button>
          <h1 className="text-xl font-bold text-blue-600">AuralParser</h1>
        </div>
        <button 
          onClick={() => onNavigate('settings')}
          className="w-8 h-8 rounded-full bg-blue-100 flex items-center justify-center text-blue-700 font-bold text-sm hover:bg-blue-200 transition-colors"
        >
          JD
        </button>
      </header>

      {/* Sidebar */}
      <aside className={`
        fixed inset-y-0 left-0 z-30 w-64 bg-white border-r border-slate-200 transform transition-transform duration-300 ease-in-out
        md:relative md:translate-x-0 flex flex-col
        ${sidebarOpen ? 'translate-x-0' : '-translate-x-full'}
      `}>
        <div className="p-6 hidden md:flex items-center gap-3">
          <div className="w-8 h-8 bg-blue-600 rounded-lg flex items-center justify-center text-white font-bold">
            AP
          </div>
          <h1 className="text-xl font-bold text-slate-900">AuralParser</h1>
        </div>

        <nav className="mt-6 px-4 space-y-1 flex-1">
          {navItems.map(item => {
            if (!item.always && !hasData) return null;
            const active = currentScreen === item.id || (currentScreen === 'processing' && item.id === 'upload') || (currentScreen === 'lesson-editor' && item.id === 'builder');
            return (
              <button
                key={item.id}
                onClick={() => {
                  onNavigate(item.id);
                  setSidebarOpen(false);
                }}
                className={`w-full flex items-center gap-3 px-4 py-3 rounded-lg text-sm font-medium transition-colors ${
                  active 
                    ? 'bg-blue-50 text-blue-700' 
                    : 'text-slate-600 hover:bg-slate-50 hover:text-slate-900'
                }`}
              >
                <item.icon size={20} className={active ? 'text-blue-600' : 'text-slate-400'} />
                {item.label}
              </button>
            );
          })}
        </nav>

        <div className="p-4 border-t border-slate-200 space-y-2">
          <button 
            onClick={() => {
              onNavigate('settings');
              setSidebarOpen(false);
            }}
            className={`w-full flex items-center gap-3 px-4 py-3 rounded-lg text-sm font-medium transition-colors ${
              currentScreen === 'settings' 
                ? 'bg-blue-50 text-blue-700' 
                : 'text-slate-600 hover:bg-slate-50 hover:text-slate-900'
            }`}
          >
            <Settings size={20} className={currentScreen === 'settings' ? 'text-blue-600' : 'text-slate-400'} />
            Settings
          </button>
          <button 
            onClick={() => {
              if (window.confirm('Are you sure you want to sign out?')) {
                if (onSignOut) onSignOut();
              }
            }}
            className="w-full flex items-center gap-3 px-4 py-3 rounded-lg text-sm font-medium text-red-600 hover:bg-red-50 transition-colors"
          >
            <LogOut size={20} className="text-red-400" />
            Sign Out
          </button>
        </div>
      </aside>

      {/* Overlay */}
      {sidebarOpen && (
        <div 
          className="fixed inset-0 bg-slate-900/50 z-20 md:hidden"
          onClick={() => setSidebarOpen(false)}
        />
      )}

      {/* Main Content */}
      <main className="flex-1 flex flex-col min-h-screen overflow-hidden">
        <header className="hidden md:flex bg-white border-b border-slate-200 px-8 py-4 items-center justify-between sticky top-0 z-10">
          <h2 className="text-xl font-semibold text-slate-800 capitalize">
            {currentScreen.replace('-', ' ')}
          </h2>
          <div className="flex items-center gap-4">
            <button 
              onClick={() => alert('No new notifications')}
              className="p-2 text-slate-400 hover:text-slate-600 transition-colors relative"
            >
              <Bell size={20} />
              <span className="absolute top-1.5 right-1.5 w-2 h-2 bg-orange-500 rounded-full"></span>
            </button>
            <button 
              onClick={() => onNavigate('settings')}
              className="w-9 h-9 rounded-full bg-blue-100 border border-blue-200 flex items-center justify-center text-blue-700 font-bold text-sm hover:bg-blue-200 transition-colors"
            >
              JD
            </button>
          </div>
        </header>
        
        <div className="flex-1 overflow-auto p-4 md:p-8">
          <div className="max-w-5xl mx-auto">
            {children}
          </div>
        </div>
      </main>
    </div>
  );
}
