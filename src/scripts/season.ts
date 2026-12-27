// The rule of the setting `auto`: which effect a day has, by the date on the visitor's clock.
export function effectOn(date: Date) {
  // The month and the day as one number: 1231 is 31 December, 106 is 6 January.
  const day = (date.getMonth() + 1) * 100 + date.getDate();
  if (day === 1231 || day === 101) return "fireworks";
  if (day >= 1201 || day <= 106) return "snow";
}
