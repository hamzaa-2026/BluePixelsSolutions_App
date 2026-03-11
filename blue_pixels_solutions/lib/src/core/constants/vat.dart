 enum GccCountry { ae, sa, qa, kw, bh, om }
 const Map<GccCountry, double> vatRates = {
   GccCountry.ae: 0.05,
   GccCountry.sa: 0.15,
   GccCountry.qa: 0.0,
   GccCountry.kw: 0.0,
   GccCountry.bh: 0.10,
   GccCountry.om: 0.05,
 };
 double vatRateFor(GccCountry country) => vatRates[country] ?? 0.0;
 double vatAmount({required double price, required GccCountry country}) => price * vatRateFor(country);
double totalWithVat({required double price, required GccCountry country}) => price + vatAmount(price: price, country: country);
