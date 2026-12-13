const fs = require('fs');
const path = require('path');

const booksRoot = path.join(__dirname, 'assets', 'books');
const indexPath = path.join(__dirname, 'index.html');

function toTitle(slug) {
  return slug
    .replace(/\.pdf$/i, '')
    .replace(/[-_]+/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
    .replace(/\b\w/g, (c) => c.toUpperCase());
}

const folders = [];
if (fs.existsSync(booksRoot)) {
  const entries = fs.readdirSync(booksRoot, { withFileTypes: true })
    .filter((d) => d.isDirectory())
    .sort((a, b) => a.name.localeCompare(b.name));

  for (const dir of entries) {
    const folderPath = path.join(booksRoot, dir.name);
    const pdfs = fs.readdirSync(folderPath, { withFileTypes: true })
      .filter((f) => f.isFile() && /\.pdf$/i.test(f.name))
      .sort((a, b) => a.name.localeCompare(b.name));

    if (pdfs.length > 0) {
      folders.push({
        slug: dir.name,
        name: toTitle(dir.name),
        books: pdfs.map((pdf) => ({
          title: toTitle(pdf.name),
          description: 'Official Apex Wolf PDF edition.',
          filename: pdf.name
        }))
      });
    }
  }
}

let html = fs.readFileSync(indexPath, 'utf8');
const config = {
  headline: 'The Night Library.',
  subheadline: 'Curated books and guides from Apex Wolf—organized by folder for instant PDF download on any device.',
  folders
};

const replacement = `<script id="apex-wolf-library" type="application/json">\n${JSON.stringify(config, null, 2)}\n  </script>`;
html = html.replace(/<script id="apex-wolf-library" type="application\/json">[\s\S]*?<\/script>/, replacement);
fs.writeFileSync(indexPath, html, 'utf8');
console.log(`Updated index.html: ${folders.length} folder(s), ${folders.reduce((s, f) => s + f.books.length, 0)} book(s).`);
