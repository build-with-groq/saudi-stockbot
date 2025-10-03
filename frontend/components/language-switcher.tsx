"use client"

import { Globe } from "lucide-react"
import { Button } from "@/components/ui/button"
import { useLanguage } from "@/contexts/language-context"

export function LanguageSwitcher() {
  const { language, setLanguage, isRTL, mounted } = useLanguage()

  const toggleLanguage = () => {
    setLanguage(language === 'en' ? 'ar' : 'en')
  }

  return (
    <Button 
      variant="ghost" 
      size="icon" 
      className="hover:bg-gray-100 rounded-lg relative"
      onClick={toggleLanguage}
      title={mounted ? (language === 'en' ? 'Switch to Arabic' : 'التبديل إلى الإنجليزية') : 'Switch Language'}
    >
      <Globe className="w-5 h-5" />
      <span className={`absolute -bottom-1 -right-1 text-xs font-bold text-teal-600 bg-white rounded-full w-4 h-4 flex items-center justify-center shadow-sm border ${mounted && isRTL ? '-left-1 -right-auto' : ''}`}>
        {mounted ? (language === 'en' ? 'AR' : 'EN') : 'EN'}
      </span>
    </Button>
  )
}