fetch("http://localhost:5000/api/audit-report")
  .then(res => res.json())
  .then(data => console.log("Audit:", data));
