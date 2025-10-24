export interface Translations {
  appName: string
  clearChat: string
  dashboard: string
  marketOpen: string
  marketClosed: string
  
  welcomeMessage: string
  inputPlaceholder: string
  inputPlaceholderWithChart: string
  analyzing: string
  errorMessage: string
  chartQuestion: string
  
  tasiIndex: string
  sectors: string
  topMovers: string
  watchlist: string
  setPriceAlert: string
  stockSymbol: string
  alertPrice: string
  setAlert: string
  loading: string
  
  energy: string
  materials: string
  financials: string
  consumer: string
  technology: string
  healthcare: string
  
  liveAnalysis: string
  companyInfo: string
  priceHistory: string
  chartData: string
  chartAttached: string
  
  sar: string
  dataPoints: string
  attachedToMessage: string
}

export const translations: Record<string, Translations> = {
  en: {
    appName: "Saudi StockBot",
    clearChat: "Clear Chat",
    dashboard: "Dashboard",
    marketOpen: "Market Open",
    marketClosed: "Market Closed",
    
    welcomeMessage: "Welcome to Saudi StockBot! How can I help you with the Saudi stock market today?",
    inputPlaceholder: "Ask about Saudi stocks... (e.g., 'Show me ARAMCO stock prices')",
    inputPlaceholderWithChart: "Ask about the attached chart...",
    analyzing: "Analyzing your request...",
    errorMessage: "I'm sorry, I encountered an error while processing your request. Please try again.",
    chartQuestion: "What would you like to know about this chart?",
    
    tasiIndex: "TASI Index",
    sectors: "Sectors",
    topMovers: "Top Movers",
    watchlist: "Watchlist",
    setPriceAlert: "Set Price Alert",
    stockSymbol: "Stock Symbol",
    alertPrice: "Alert Price (SAR)",
    setAlert: "Set Alert",
    loading: "Loading...",
    
    energy: "Energy",
    materials: "Materials",
    financials: "Financials",
    consumer: "Consumer",
    technology: "Technology",
    healthcare: "Healthcare",
    
    liveAnalysis: "Live Analysis",
    companyInfo: "Company Info",
    priceHistory: "Price History",
    chartData: "Chart Data",
    chartAttached: "Chart attached",
    
    sar: "SAR",
    dataPoints: "data points",
    attachedToMessage: "Attached to your message",
  },
  ar: {
    appName: "مساعد سوق الاسهم السعودي",
    clearChat: "مسح المحادثة",
    dashboard: "لوحة التحكم",
    marketOpen: "السوق مفتوح",
    marketClosed: "السوق مغلق",

      welcomeMessage: "مرحباً بك في مساعد سوق الاسهم السعودي! كيف يمكنني مساعدتك في السوق السعودي اليوم؟",
    inputPlaceholder: "اسأل عن الأسهم السعودية... (مثال: 'أرني أسعار أسهم أرامكو')",
    inputPlaceholderWithChart: "اسأل عن الرسم البياني المرفق...",
    analyzing: "جاري تحليل طلبك...",
    errorMessage: "عذراً، واجهت خطأ أثناء معالجة طلبك. يرجى المحاولة مرة أخرى.",
    chartQuestion: "ماذا تريد أن تعرف عن هذا الرسم البياني؟",
    
    tasiIndex: "مؤشر تاسي",
    sectors: "القطاعات",
    topMovers: "الأكثر تحركاً",
    watchlist: "قائمة المراقبة",
    setPriceAlert: "تعيين تنبيه السعر",
    stockSymbol: "رمز السهم",
    alertPrice: "سعر التنبيه (ريال)",
    setAlert: "تعيين التنبيه",
    loading: "جاري التحميل...",
    
    energy: "الطاقة",
    materials: "المواد الأساسية",
    financials: "المالية",
    consumer: "السلع الاستهلاكية",
    technology: "التقنية",
    healthcare: "الرعاية الصحية",
    
    liveAnalysis: "التحليل المباشر",
    companyInfo: "معلومات الشركة",
    priceHistory: "تاريخ الأسعار",
    chartData: "بيانات الرسم البياني",
    chartAttached: "رسم بياني مرفق",
    
    sar: "ريال",
    dataPoints: "نقطة بيانات",
    attachedToMessage: "مرفق برسالتك",
  }
}

export type Language = 'en' | 'ar'

export const isRTL = (language: Language): boolean => language === 'ar'
