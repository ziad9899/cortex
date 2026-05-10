/// Compact Arabic stopword list. Not exhaustive — just enough to keep
/// keyword extraction and similarity scoring from drowning in particles.
const Set<String> arabicStopwords = {
  'في', 'من', 'إلى', 'على', 'عن', 'مع', 'هذا', 'هذه', 'ذلك',
  'التي', 'الذي', 'أن', 'إن', 'كان', 'يكون', 'كانت', 'كنت',
  'أنا', 'أنت', 'هو', 'هي', 'نحن', 'هم', 'هن',
  'كل', 'بعض', 'ما', 'لا', 'لم', 'لن', 'قد', 'لكن', 'ثم', 'أو',
  'إذا', 'كأن', 'هل', 'أي', 'كيف', 'متى', 'أين', 'هنا', 'هناك',
  'لها', 'له', 'لي', 'لك', 'لكم', 'لهم',
  'الى', 'ال', 'بل', 'حتى', 'إذ', 'حين', 'عند', 'عندما',
  'فيه', 'فيها', 'يا', 'بين', 'بعد', 'قبل', 'حول', 'فقط',
  'أيضا', 'أيضًا', 'جدا', 'جدًا', 'كذلك', 'سوف', 'كما',
};

const Set<String> englishStopwords = {
  'a', 'an', 'the', 'is', 'are', 'was', 'were', 'be', 'been', 'being',
  'have', 'has', 'had', 'do', 'does', 'did', 'will', 'would', 'could',
  'should', 'may', 'might', 'can', 'must', 'shall', 'am',
  'of', 'in', 'on', 'at', 'by', 'for', 'to', 'from', 'with', 'about',
  'as', 'into', 'through', 'during', 'before', 'after', 'above', 'below',
  'between', 'against', 'this', 'that', 'these', 'those', 'i', 'you',
  'he', 'she', 'it', 'we', 'they', 'my', 'your', 'his', 'her', 'its',
  'our', 'their', 'and', 'or', 'but', 'if', 'then', 'so', 'not', 'no',
  'yes', 'just', 'than', 'too', 'very', 'such', 'some', 'any',
  'me', 'us', 'them', 'who', 'what', 'when', 'where', 'why', 'how',
};
